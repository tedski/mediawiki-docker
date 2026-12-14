# Custom MediaWiki image with PluggableAuth + OpenIDConnect for authentik SSO.
# Published to ghcr.io/tedski/mediawiki:latest (see .github/workflows/buildpush.yml).

FROM mediawiki:stable

# The stock image ships vendor/ and a composer.json that merge-includes
# composer.local.json, but has no composer binary — provide one.
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# composer extracts Packagist zips; the image ships neither php-zip nor unzip.
RUN apt-get update \
    && apt-get install -y --no-install-recommends unzip \
    && rm -rf /var/lib/apt/lists/*

# MediaWiki's UDPTransport (the statsd sink configured via $wgStatsTarget)
# uses socket_create and the AF_INET/AF_INET6 constants from the sockets
# extension, which the base image does not ship.
RUN docker-php-ext-install sockets

# OpenIDConnect is not published to Packagist, so it is vendored here at a
# pinned commit (extensions/OpenIDConnect; see README — not Dependabot-tracked).
COPY extensions/OpenIDConnect/ /var/www/html/extensions/OpenIDConnect/

# Add PluggableAuth (Packagist, Dependabot-bumped) and the vendored extension's
# composer.json (jumbojett OIDC lib) to the base merge-plugin input.
COPY composer.local.json /var/www/html/composer.local.json

# Resolve the new dependencies against MediaWiki's exact-pinned core. Core pins
# are exact, so this only adds pluggable-auth + jumbojett/openid-connect-php.
RUN composer update --no-dev --no-interaction --no-ansi \
    && composer clear-cache

# Nothing else static: LocalSettings.php and the metrics mapping are mounted by
# the ansible role (roles/wiki), mirroring the netbox-config volume pattern.