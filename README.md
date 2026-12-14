# mediawiki-docker

Custom MediaWiki container image with PluggableAuth + OpenIDConnect SSO,
published to `ghcr.io/tedski/mediawiki:latest`.

Base: `mediawiki:stable` (official docker image).
Also consumes `wikimedia/mediawiki-extensions-OpenIDConnect`
(MIT) — vendored at `extensions/OpenIDConnect` because it is not on Packagist.

## What it adds

- **PluggableAuth** (`mediawiki/pluggable-auth`, Packagist) — auth framework.
- **OpenIDConnect** (vendored, pinned commit) — OIDC relying party.
  Current pin: `015765d` (master, 2026-12-11), requires MediaWiki >= 1.42 and
  PluggableAuth >= 7.4. **Not Dependabot-tracked**: to bump, re-vendor
  `extensions/OpenIDConnect` from
  https://github.com/wikimedia/mediawiki-extensions-OpenIDConnect and let the
  buildpush workflow publish the new `:latest`.
- **PHP `sockets` extension** — upstream `mediawiki:stable` omits it, but
  MediaWiki's UDPTransport (the statsd sink behind `$wgStatsTarget`) needs
  `AF_INET`/`AF_INET6` from it; without it, enabling statsd fatals every
  request path (`Undefined constant "Wikimedia\AF_INET"`).
- **Composer + `unzip`** — the stock image ships neither; both are required to
  resolve the extensions at build time.

Dependencies are resolved at build time: the Dockerfile copies
`composer.local.json` into the image (MediaWiki's merge-plugin input) and runs
`composer update` against MediaWiki's exact-pinned core, so core stays fixed
while pluggable-auth + jumbojett/openid-connect-php get resolved. The root
`composer.json`/`composer.lock` is the Dependabot manifest for those pins.

Runtime config (LocalSettings.php secrets, statsd exporter wiring) belongs to
the ansible repo (`roles/wiki`), not here.

## Build

```bash
gh workflow run 'build and push'
# or push to main
```

## License

Apache License 2.0. See [LICENSE](LICENSE).