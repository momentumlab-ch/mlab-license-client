# MomentumLab License Client

Shared license client for all MomentumLab WordPress plugins.

- **One key per website.** However many MomentumLab plugins are installed, the customer enters the license key once.
- **Works with and without MomentumLab Core.** With Core, the key is managed on the central *MomentumLab* page and every plugin only shows a link there. Without Core, each plugin shows the same license box; they all share the same key.
- **Never slows down the website.** The license server is asked only in the admin, in WP-Cron or WP-CLI (twice a day, 5 s timeout). In the frontend, `unlocked()` reads the stored answer.
- **Never breaks the website.** An expired license switches paid features off; free features keep working. If the server cannot be reached, or a firewall in front of it refuses the request, unlocked features keep working for 7 days. Only a refusal of the license server itself (error code `mlab_ls_…`) locks them at once.

## How it is shipped

The library is not a plugin and customers never install it. Every plugin bundles a copy in `lib/mlab-license-client/`. All copies on a site register themselves; the newest version is booted once, the others stay idle (the same approach as Plugin Update Checker).

```bash
bin/sync-to.sh ../mlab-seo
```

## Use in a plugin

```php
// Main plugin file.
require_once __DIR__ . '/lib/mlab-license-client/load.php';

// From "plugins_loaded" on:
if ( mlab_license()->unlocked( 'mlab-seo-pro' ) ) {
	// Pro features.
}

// Settings page:
mlab_license()->render_box( 'mlab-seo-pro' );
```

| Method | HTTP | Purpose |
|---|---|---|
| `unlocked( $slug )` | no | Whether the license unlocks a product or feature slug. |
| `products()` | no | Products of the last catalog (name, version, main file, unlocked). |
| `state()` | no | `status` (`none`, `valid`, `invalid`, `unreachable`), `message`, times. |
| `refresh( $force )` | admin/cron only | Asks the server when the answer is older than 12 h (or always with `$force`). |
| `save_key( $key )` | yes | Stores and checks a key; `''` removes it. |
| `request_args()` | no | Headers and timeout for other requests to the server, e.g. update checks. |
| `render_box( $slug )` | no | License box; a link only when a central page exists. |

Hooks:

- `mlab_license_changed` (action): the set of unlocked products changed.
- `mlab_license_admin_url` (filter): URL of the central license page; MomentumLab Core sets it.

Constants in `wp-config.php` (optional):

- `MLAB_LICENSE_KEY`: fixes the key; the form is locked.
- `MLAB_LICENSE_SERVER_URL`: other server, for tests only.

## Refresh route

`POST /wp-json/mlab-license/v1/refresh` (since 1.1.0) lets the license server ask a site to re-check its license at once. The route is public but only triggers the same check as `refresh( true )`:

- It runs at most once per 60 seconds (option `mlab_license_ping_at`); further calls in that window do nothing.
- Without a license key it does nothing.
- When the catalog names a newer version of a product (since 1.2.0), the cron event `mlab_license_update_check` lets the updater of that plugin (Plugin Update Checker) look at once, so the update appears in the update list of WordPress.
- The response is always `{ "ok": true }`: no state, no products, no key, no errors. It unlocks nothing; only the answer of the license server does.

Keys stored by older versions of MomentumLab Core (`mlab_core_license_key`) or MomentumLab SEO (`mlab_seo_license`) are taken over once.

## Products on the license server

Paid features get their own unlock slug without a download, for example `mlab-seo` (free plugin, updates for everyone) and `mlab-seo-pro` (paid unlock). A free product is unlocked for everyone, so it must never be used to gate paid features.

## Versioning

`load.php` registers the version of the copy (`MLAB_License_Client_Registry::add( 'x.y.z', … )`) and must stay backwards compatible. Classes live in `MomentumLab\LicenseClient\V1`; a breaking change needs a new namespace.

## Release

Merging a new version to `main` creates the tag and the release automatically (`.github/workflows/release.yml`), with the text from `CHANGELOG.md`. Raise the version in three places:

1. `load.php`
2. `Client::VERSION` in `src/class-client.php`
3. a new section at the top of `CHANGELOG.md`

`bin/check-version.sh` turns a pull request red when the shipped files (`load.php`, `src`, `languages`, `LICENSE`) changed without a new version. Changes to documentation, tests or workflows need no release.

## Development

```bash
composer install
composer test
composer lint
bash tests/check-version.sh
```
