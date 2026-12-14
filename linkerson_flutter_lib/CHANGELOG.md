## 0.2.0

- `MatchResponse` has two new fields: `linkId`, the short id of the matched
  link, and `url`, the link URL with the `utm_*` parameters of the click.
  `utmParameters` returns those parameters as a map. Both fields are `null`
  when the backend does not send them.
- Fixed: the first-launch match rebuilt the backend response and dropped
  everything but `payload`, including `confidence`. It is now returned as is.
- On later launches `match` fills `linkId`, and `url` when the id came from
  the URL you passed.
- Fixed: the Google Play install referrer was never sent. The SDK looked for
  keys the backend does not use (`referrer_code`, `code`, `ref`), so every
  Android install fell back to the fingerprint match. A Linkerson referrer
  (a bare link id, or `link_id=…&utm_*=…`, URL-encoded or not) is now sent
  unchanged, which gives an exact match with `confidence` 1.0. Other
  referrers, such as an organic Play install, are not sent, so those
  installs keep using the fingerprint match.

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
