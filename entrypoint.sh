#!/bin/bash
# Start YW Wiki in the container: wait for Postgres, install once, create the
# admins, then run Apache.
set -euo pipefail

cd /var/www/html

PORT="${PORT:-10000}"
DB_PORT="${DB_PORT:-5432}"
DB_SSL="${DB_SSL:-1}"
CONF="/var/www/html/LocalSettings.php"
EXTRA="/usr/local/share/mediawiki/LocalSettings.extra.php"
ADMINS="yellowworld luma ziad goodguy1080 exyvt btreeg"

if [ -z "${DB_HOST:-}" ]; then
	echo "DB_HOST is not set. Add the database settings to this service." >&2
	exit 1
fi

php_connect() {
	php -r '
		$ssl = getenv( "DB_SSL" ) === "1" ? ";sslmode=require" : "";
		$dsn = "pgsql:host=" . getenv( "DB_HOST" ) . ";port=" . ( getenv( "DB_PORT" ) ?: "5432" ) . ";dbname=" . getenv( "DB_NAME" ) . $ssl;
		$pdo = new PDO( $dsn, getenv( "DB_USER" ), getenv( "DB_PASS" ), [ PDO::ATTR_TIMEOUT => 10 ] );
		exit( 0 );
	' >/dev/null 2>&1
}

php_installed() {
	php -r '
		$ssl = getenv( "DB_SSL" ) === "1" ? ";sslmode=require" : "";
		$dsn = "pgsql:host=" . getenv( "DB_HOST" ) . ";port=" . ( getenv( "DB_PORT" ) ?: "5432" ) . ";dbname=" . getenv( "DB_NAME" ) . $ssl;
		$pdo = new PDO( $dsn, getenv( "DB_USER" ), getenv( "DB_PASS" ), [ PDO::ATTR_TIMEOUT => 10 ] );
		$pdo->query( "SELECT 1 FROM site_stats LIMIT 1" );
		exit( 0 );
	' >/dev/null 2>&1
}

echo "Waiting for the database..."
for _ in $(seq 1 30); do
	if php_connect; then
		break
	fi
	sleep 2
done
if ! php_connect; then
	echo "The database is not reachable." >&2
	exit 1
fi

if [ "$DB_SSL" = "1" ]; then
	SSL_PHP="true"
	INSTALL_ARGS=( --dbssl )
else
	SSL_PHP="false"
	INSTALL_ARGS=()
fi

if php_installed; then
	echo "The wiki tables exist. Writing the configuration."
	cat >"$CONF" <<PHP
<?php
if ( !defined( 'MEDIAWIKI' ) ) {
	exit;
}
\$wgDBtype = "postgres";
\$wgDBserver = "${DB_HOST}";
\$wgDBport = "${DB_PORT}";
\$wgDBname = "${DB_NAME}";
\$wgDBuser = "${DB_USER}";
\$wgDBpassword = "${DB_PASS}";
\$wgDBssl = ${SSL_PHP};
\$wgSecretKey = "${WIKI_SECRET_KEY}";
\$wgUpgradeKey = "${WIKI_UPGRADE_KEY}";
PHP
else
	echo "Installing MediaWiki."
	php maintenance/install.php \
		--dbtype=postgres \
		--dbserver="${DB_HOST}" \
		--dbport="${DB_PORT}" \
		--dbname="${DB_NAME}" \
		--dbuser="${DB_USER}" \
		--dbpass="${DB_PASS}" \
		"${INSTALL_ARGS[@]}" \
		--server="https://${RENDER_EXTERNAL_HOSTNAME:-localhost}" \
		--scriptpath="" \
		--lang=en \
		--pass="${WIKI_ADMIN_PASS}" \
		--confpath=/var/www/html \
		"YW Wiki" "Admin"
fi

echo "Adding the site settings."
printf '\n' >>"$CONF"
cat "$EXTRA" >>"$CONF"

php maintenance/run.php update --quick

user_exists() {
	echo 'echo ( User::newFromName( getenv( "ADMIN_CHECK" ) )->getId() ? "yes" : "no" );' \
		| ADMIN_CHECK="$1" php maintenance/run.php eval 2>/dev/null | grep -q yes
}

echo "Checking the administrator accounts."
for u in $ADMINS; do
	key="ADMIN_PASS_$(echo "$u" | tr '[:lower:]' '[:upper:]')"
	pass="${!key:-}"
	if [ -z "$pass" ]; then
		continue
	fi
	if user_exists "$u"; then
		echo "  $u: exists"
	else
		php maintenance/createAndPromote.php --sysop --bureaucrat --interface-admin "$u" "$pass" >/dev/null
		echo "  $u: created"
	fi
done

chown -R www-data:www-data images cache

cat > /etc/apache2/conf-available/yw-wiki-hardening.conf <<'CONF'
<FilesMatch "^(composer\.(json|lock)|LocalSettings\.php)$">
	Require all denied
</FilesMatch>
<Directory /var/www/html/images>
	php_admin_flag engine off
	Require all granted
</Directory>
CONF
a2enconf yw-wiki-hardening >/dev/null

sed -i "s/^Listen 80\$/Listen ${PORT}/" /etc/apache2/ports.conf
sed -i "s/<VirtualHost \*:80>/<VirtualHost *:${PORT}>/" /etc/apache2/sites-enabled/000-default.conf
grep -q "^ServerName" /etc/apache2/apache2.conf || echo "ServerName localhost" >>/etc/apache2/apache2.conf

echo "Starting Apache on port ${PORT}."
exec apache2-foreground
