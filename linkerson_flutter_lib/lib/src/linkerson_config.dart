import 'package:dio/dio.dart';
import 'package:linkerson_flutter_lib/src/core/app_config/app_config.dart';

class LinkersonConfig {
  const LinkersonConfig({
    required this.apiKey,
    this.appConfig = AppConfig.production,
    this.connectTimeout = const Duration(milliseconds: 5000),
    this.receiveTimeout = const Duration(milliseconds: 5000),
    this.additionalInterceptors,
  }) : assert(apiKey != '', 'apiKey must not be empty');

  final String apiKey;
  final AppConfig appConfig;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final List<Interceptor>? additionalInterceptors;
}
