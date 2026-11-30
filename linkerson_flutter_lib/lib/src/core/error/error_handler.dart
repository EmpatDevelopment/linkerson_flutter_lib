import 'package:dio/dio.dart';
import 'package:linkerson_flutter_lib/src/core/error/failures.dart';
import 'package:linkerson_flutter_lib/src/core/utils/type_aliases.dart';

LinkersonFailure errorHandler(
  Object error, [
  LinkersonFailure? defaultFailure,
]) {
  if (error is LinkersonFailure) {
    return error;
  }

  if (error is DioException) {
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return const LinkersonNetworkFailure();
    }

    final statusCode = error.response?.statusCode;
    if (statusCode != null) {
      return LinkersonServerFailure(
        statusCode: statusCode,
        message: error.response?.statusMessage ?? 'Server error',
      );
    }

    return LinkersonUnknownFailure(message: error.message ?? 'Dio error');
  }

  if (error is FormatException) {
    return const LinkersonParseFailure(message: 'Failed to parse response');
  }

  return defaultFailure ?? const LinkersonUnknownFailure();
}

/// Wraps an async call in a try/catch and converts any error to [LinkersonFailure].
FutureFailable<T> safeCall<T>(Future<T> Function() fn) async {
  try {
    return Right(await fn());
  } catch (error) {
    return Left(errorHandler(error));
  }
}
