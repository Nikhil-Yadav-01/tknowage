/// Sealed Functional Result pattern for type-safe exception handling
sealed class Result<T> {
  const Result();

  factory Result.success(T data) = Success<T>;
  factory Result.failure(String message, [Object? exception]) = Failure<T>;

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  T? get dataOrNull => isSuccess ? (this as Success<T>).data : null;
  String? get errorOrNull => isFailure ? (this as Failure<T>).message : null;
  Object? get exceptionOrNull =>
      isFailure ? (this as Failure<T>).exception : null;

  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(String message, Object? exception) onFailure,
  }) {
    if (this is Success<T>) {
      return onSuccess((this as Success<T>).data);
    } else {
      final f = this as Failure<T>;
      return onFailure(f.message, f.exception);
    }
  }
}

class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

class Failure<T> extends Result<T> {
  final String message;
  final Object? exception;
  const Failure(this.message, [this.exception]);
}
