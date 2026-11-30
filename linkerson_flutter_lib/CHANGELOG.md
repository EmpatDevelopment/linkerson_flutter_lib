## 0.1.2

- Declared supported platforms (Android, iOS) in `pubspec.yaml`. pub.dev
  listed the package as Android-only because platform detection followed
  `device_info_plus` into its Windows implementation.

## 0.1.1

- Fixed: the time zone fallback never ran because the platform call was
  returned without `await` (and `ArgumentError` was not caught).
- Dependency ranges now also allow the latest majors: `device_info_plus` 13,
  `equatable` 3, `flutter_secure_storage` 11, `flutter_timezone` 5,
  `play_install_referrer` 0.6. Older majors keep working, so apps on older
  Flutter versions are not forced to upgrade.
- Code formatted with `dart format`.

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
