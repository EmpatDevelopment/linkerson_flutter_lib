## 0.1.0

- First public release on pub.dev. Source moved to GitHub.
- **Breaking:** `AppConfig.production` now points to the production backend
  `https://linkerson.io`. Keys issued on any other environment need
  `appConfig: Config(apiHostName: '<that host>')`.
- `AppConfig` and `Config` are exported from the package barrel, so custom
  backends no longer need `src/` imports.
- README rewritten as an integration guide.

## 0.0.1

- Initial release of Linkerson Flutter library.
- Added fingerprint matching flow.
- Added deep link matching flow with `link_id` extraction.
- Added typed failures and response model.
- Added unit tests for Linkerson flow and matcher components.
