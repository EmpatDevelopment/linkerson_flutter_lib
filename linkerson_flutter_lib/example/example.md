# Example

```dart
import 'package:linkerson_flutter_lib/linkerson_flutter_lib.dart';

final linkerson = Linkerson.create(
  config: const LinkersonConfig(
    apiKey: String.fromEnvironment('LINKERSON_API_KEY'),
  ),
);

/// Call on app start (no url) and for every link that opens the app.
Future<Map<String, dynamic>?> resolveLink({String? incomingUrl}) async {
  final result = await linkerson.match(url: incomingUrl);
  return result.fold((failure) => null, (response) => response.payload);
}
```

See the [README](https://pub.dev/packages/linkerson_flutter_lib) for the full integration guide.
