FROM php:8.3-apache

RUN apt-get update \
	&& apt-get install -y --no-install-recommends \
		git unzip libicu-dev libpng-dev libjpeg62-turbo-dev libfreetype6-dev \
		libzip-dev libonig-dev libpq-dev lua5.1 python3-pygments ghostscript \
	&& rm -rf /var/lib/apt/lists/* \
	&& docker-php-ext-configure gd --with-jpeg --with-freetype \
	&& docker-php-ext-install -j"$(nproc)" calendar intl mbstring gd zip opcache pdo_pgsql pgsql

COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

WORKDIR /var/www/html

# MediaWiki core (the fork this site is built from).
RUN git clone --depth 1 https://github.com/yellowworldtotmu/mediawiki.git . \
	&& rm -rf .git

# Skins and extensions bundled with the site.
RUN for e in \
		CategoryTree Cite CiteThisPage CodeEditor ConfirmEdit Gadgets ImageMap InputBox \
		Math MultimediaViewer Nuke OATHAuth PageImages ParserFunctions PdfHandler Poem \
		ReplaceText Scribunto SecureLinkFixer SpamBlacklist SyntaxHighlight_GeSHi \
		TemplateData TextExtracts TitleBlacklist VisualEditor WikiEditor; do \
		git clone --depth 1 "https://gerrit.wikimedia.org/r/mediawiki/extensions/$e" "extensions/$e"; \
	done \
	&& git clone --depth 1 https://gerrit.wikimedia.org/r/mediawiki/skins/Vector skins/Vector \
	&& git clone --depth 1 https://gerrit.wikimedia.org/r/mediawiki/skins/MonoBook skins/MonoBook \
	&& rm -rf extensions/*/.git skins/*/.git

COPY composer.local.json /var/www/html/composer.local.json
RUN composer update --no-dev --no-interaction --no-progress

COPY LocalSettings.extra.php /usr/local/share/mediawiki/LocalSettings.extra.php
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

RUN mkdir -p images cache \
	&& chown -R www-data:www-data images cache \
	&& printf 'memory_limit = 512M\nupload_max_filesize = 64M\npost_max_size = 64M\nmax_execution_time = 300\n' \
		> /usr/local/etc/php/conf.d/mediawiki.ini

EXPOSE 10000
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
