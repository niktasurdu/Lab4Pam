import 'error/failures.dart';

/// Rezultatul unei operații: fie succes cu date (Ok), fie eșec (Err).
/// Use case-urile și repository-urile întorc Result în loc să arunce excepții.
sealed class Result<T> {
  const Result();

  R when<R>({
    required R Function(T data) ok,
    required R Function(Failure failure) err,
  }) {
    final self = this;
    return switch (self) {
      Ok<T>(:final data) => ok(data),
      Err<T>(:final failure) => err(failure),
    };
  }
}

class Ok<T> extends Result<T> {
  const Ok(this.data);
  final T data;
}

class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}
