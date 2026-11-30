import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import 'package:linkerson_flutter_lib/src/linkerson_config.dart';

class DioFactory {
  DioFactory._();

  static Dio buildLinkersonDio({
    required LinkersonConfig config,
    required Future<String> deviceId,
  }) {
    final client = Dio(
      BaseOptions(
        baseUrl: config.appConfig.apiBaseUrl,
        connectTimeout: config.connectTimeout,
        receiveTimeout: config.receiveTimeout,
      ),
    );

    client.options.headers = <String, dynamic>{
      'content-type': 'application/json',
      'accept': 'application/json',
      if (config.apiKey.isNotEmpty) 'authorization': 'Bearer ${config.apiKey}',
    };

    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            final id = await deviceId;
            options.headers['X-Device-Id'] = id;
          } catch (e) {
            developer.log(
              'Failed to get device ID for request header',
              error: e,
              name: 'DioFactory',
            );
          }
          handler.next(options);
        },
      ),
    );

    if (config.additionalInterceptors?.isNotEmpty == true) {
      client.interceptors.addAll(config.additionalInterceptors!);
    }

    return client;
  }
}
