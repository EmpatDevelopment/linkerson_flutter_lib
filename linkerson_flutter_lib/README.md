# Linkerson Flutter SDK

Flutter SDK for [Linkerson](https://linkerson.io), a privacy-first deferred deep linking service.

With Linkerson one link works for everyone:

- if the app is installed, the link opens it on the right screen;
- if it isn't, the link sends the user to the store, and after install the app
  still gets the link's payload on first launch (deferred deep linking).

The SDK resolves that payload for you. It does not open screens by itself:
you get a `Map<String, dynamic>` and route the user in your app.

## Features

- First-launch matching: device fingerprint plus the Google Play install referrer on Android.
- Link matching for links opened while the app is installed (`link_id` is extracted from the URL).
- Link generation from the app, with Open Graph metadata for previews.
- Typed results: every call returns either a `LinkersonFailure` or a value, no exceptions.

## Getting started

### 1. Get an API key

Sign in to the [Linkerson dashboard](https://linkerson.io), create a project
and an environment, set the iOS and Android app details, and copy the
environment's API key. Each environment also has its own link domain;
you'll need it for step 3.

### 2. Install

```yaml
dependencies:
  linkerson_flutter_lib: ^0.1.0
```

```bash
flutter pub get
```

### 3. Let links open the app

Links that open an installed app are plain Universal Links (iOS) and App Links
(Android) on your environment's link domain. Set them up once in the host app:

- **iOS:** in Xcode, *Signing & Capabilities → Associated Domains*, add
  `applinks:<your-link-domain>`.
- **Android:** in `AndroidManifest.xml`, add an intent filter to the main activity:

```xml
<intent-filter android:autoVerify="true">
  <action android:name="android.intent.action.VIEW" />
  <category android:name="android.intent.category.DEFAULT" />
  <category android:name="android.intent.category.BROWSABLE" />
  <data android:scheme="https" android:host="your-link-domain" />
</intent-filter>
```

To receive incoming links in Dart, use any deep link package you already have,
for example [`app_links`](https://pub.dev/packages/app_links).

### 4. Create the client

Create one instance and reuse it.

```dart
import 'package:linkerson_flutter_lib/linkerson_flutter_lib.dart';

final linkerson = Linkerson.create(
  config: const LinkersonConfig(
    apiKey: String.fromEnvironment('LINKERSON_API_KEY'),
  ),
);
```

With a service locator:

```dart
sl.registerLazySingleton<Linkerson>(
  () => Linkerson.create(
    config: const LinkersonConfig(
      apiKey: String.fromEnvironment('LINKERSON_API_KEY'),
    ),
  ),
);
```

### 5. Match on launch and on every incoming link

`match` is the main entry point. Call it once on app start, and again every
time a link opens the app:

- on the first launch after install it runs the deferred (fingerprint) match;
- on later launches it resolves the link you pass as `url`.

```dart
Future<void> handleLink({String? incomingUrl}) async {
  final result = await linkerson.match(url: incomingUrl);

  result.fold(
    (failure) {
      // Network, server or parsing problem. Log it and continue normally.
    },
    (response) {
      final payload = response.payload;
      if (payload == null) return; // No link to handle.

      switch (payload['screen']) {
        case 'product':
          // router.push('/product/${payload['id']}');
          break;
      }
    },
  );
}
```

Supported URL formats: `https://<domain>/l/d8n6Ba`, `myapp://open/d8n6Ba`,
`myapp://open?link_id=d8n6Ba`. If you already have the bare id, pass it as
`deepLinkIdentifier` instead of `url`.

## Generating links in the app

For share buttons and invites:

```dart
final result = await linkerson.generateDeepLink(
  payload: {'screen': 'product', 'id': '42'},
  metadata: const LinkMetadata(
    ogTitle: 'Check this out',
    ogDescription: 'Opens straight in the app',
    ogImage: 'https://example.com/preview.png',
  ),
);

result.fold(
  (failure) {},
  (link) => print(link.url), // e.g. https://<domain>/l/d8n6Ba
);
```

Don't put secrets in the payload (passwords, reset tokens): it is stored on the
server and is returned to any install of your app that opens the link.

## Lower-level calls

- `matchFingerprint()` runs only the first-launch fingerprint match, without the
  first-launch bookkeeping. `MatchResponse.confidence` is in the range 0.0–1.0.
- `getDeepLink(deepLinkIdentifier: ...)` fetches a link's payload by id.

## Configuration

`LinkersonConfig` fields:

| Field | Default | Purpose |
|---|---|---|
| `apiKey` | required | Environment API key from the dashboard |
| `appConfig` | `AppConfig.production` | Backend to use |
| `connectTimeout` | 5 s | Dio connect timeout |
| `receiveTimeout` | 5 s | Dio receive timeout |
| `additionalInterceptors` | none | Extra Dio interceptors, e.g. logging |

Backends:

- `AppConfig.production`: `https://linkerson.io`.
- `Config(apiHostName: '...')`: any other host, e.g. a staging environment.

API keys only work on the environment that issued them.

## Errors

Every call returns `LinkersonFailure` on error:

- `LinkersonNetworkFailure`: no connection or a timeout;
- `LinkersonServerFailure`: an HTTP error, with `statusCode` and `message`;
- `LinkersonParseFailure`: an unexpected response shape;
- `LinkersonUnknownFailure`: anything else.

## Privacy

Fingerprint matching uses device and screen characteristics and the time zone,
plus the install referrer on Android. Describe this in your app's privacy policy
and in the App Store and Google Play data-safety forms.

## License

MIT, see [LICENSE](LICENSE).
