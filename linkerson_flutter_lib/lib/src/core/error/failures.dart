import 'package:equatable/equatable.dart';

sealed class LinkersonFailure extends Equatable {
  const LinkersonFailure({
    required this.message,
    this.statusCode,
  });

  final String message;
  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];

  @override
  String toString() {
    return '$runtimeType(message: $message, statusCode: $statusCode)';
  }
}

class LinkersonUnknownFailure extends LinkersonFailure {
  const LinkersonUnknownFailure({super.message = 'Unknown failure'});
}

class LinkersonNetworkFailure extends LinkersonFailure {
  const LinkersonNetworkFailure({super.message = 'No internet connection'});
}

class LinkersonServerFailure extends LinkersonFailure {
  const LinkersonServerFailure({
    required int statusCode,
    required super.message,
  }) : super(statusCode: statusCode);
}

class LinkersonParseFailure extends LinkersonFailure {
  const LinkersonParseFailure({super.message = 'Failed to parse response'});
}
