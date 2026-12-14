import 'package:equatable/equatable.dart';

import '../errors/failures.dart';

/// The outcome of an operation that can fail in an expected way.
///
/// Repositories and use cases return a [Result] instead of throwing, so that
/// failure handling is explicit in every caller's type signature. Consume it
/// with Dart pattern matching:
///
/// ```dart
/// switch (await getProducts()) {
///   case Success(:final value): ...
///   case FailureResult(:final failure): ...
/// }
/// ```
///
/// A hand-written type is used instead of `dartz`/`fpdart` to avoid pulling a
/// functional-programming library into the project for a single type.
sealed class Result<T> extends Equatable {
  const Result();

  bool get isSuccess => this is Success<T>;

  bool get isFailure => this is FailureResult<T>;

  /// Collapses both outcomes into a single value.
  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(Failure failure) onFailure,
  }) => switch (this) {
    Success<T>(:final value) => onSuccess(value),
    FailureResult<T>(:final failure) => onFailure(failure),
  };
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;

  @override
  List<Object?> get props => [value];
}

final class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
