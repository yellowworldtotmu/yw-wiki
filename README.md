# YW Wiki

Docker image for the YW Wiki MediaWiki site (Render web service + Render Postgres).

- MediaWiki core: https://github.com/yellowworldtotmu/mediawiki
- Skins: Vector, MonoBook
- Extensions: the usual MediaWiki bundle
- Editing is limited to administrators
- Administrators: yellowworld, luma, ziad, goodguy1080, exyvt, btreeg

The container installs MediaWiki on first start and adds the site settings.

Required environment variables:

| Key | Meaning |
| --- | --- |
| DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASS | Postgres connection |
| WIKI_SECRET_KEY, WIKI_UPGRADE_KEY | MediaWiki secret values |
| WIKI_ADMIN_PASS | Initial Admin password |
| ADMIN_PASS_YELLOWWORLD ... ADMIN_PASS_BTREEG | Passwords for the six admins |

Uploads live on the container disk, so uploaded files are lost on each deploy.
