/// Which Linkerson backend the SDK talks to.
///
/// Use [AppConfig.production] (the default) for real apps. API keys are
/// issued per environment, so a key created on one environment does not
/// work on another.
abstract class AppConfig {
  const AppConfig({
    required this.apiHostName,
    this.scheme = 'https',
  });

  final String apiHostName;
  final String scheme;

  String get apiBaseUrl => '$scheme://$apiHostName';

  /// Production backend: `https://linkerson.io`.
  static const AppConfig production = Config(
    apiHostName: 'linkerson.io',
  );
}

/// A custom backend host, e.g. a staging or self-hosted Linkerson instance.
class Config extends AppConfig {
  const Config({
    required super.apiHostName,
    super.scheme,
  });
}
