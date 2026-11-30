import 'package:linkerson_flutter_lib/src/core/error/failures.dart';

typedef Json = Map<String, dynamic>;

sealed class Either<L, R> {
  const Either();

  bool isLeft() => this is Left<L, R>;
  bool isRight() => this is Right<L, R>;

  L? get leftOrNull => this is Left<L, R> ? (this as Left<L, R>).value : null;
  R? get rightOrNull => this is Right<L, R> ? (this as Right<L, R>).value : null;

  T fold<T>(
    T Function(L value) ifLeft,
    T Function(R value) ifRight,
  ) {
    final self = this;

    if (self is Left<L, R>) {
      return ifLeft(self.value);
    }

    return ifRight((self as Right<L, R>).value);
  }

  R getOrElse(R Function() orElse) => fold((_) => orElse(), (value) => value);
}

final class Left<L, R> extends Either<L, R> {
  const Left(this.value);

  final L value;
}

final class Right<L, R> extends Either<L, R> {
  const Right(this.value);

  final R value;
}

typedef FutureFailable<T> = Future<Either<LinkersonFailure, T>>;
typedef Failable<T> = Either<LinkersonFailure, T>;
