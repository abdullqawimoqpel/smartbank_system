abstract class Result<T> {
  const Result();
  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;
  T? get dataOrNull => isSuccess ? (this as Success<T>).data : null;
  String? get messageOrNull => isFailure ? (this as Failure<T>).message : null;

  /// Force access (throws if not success/failure)
  T get data => (this as Success<T>).data;
  String get message => (this as Failure<T>).message;
}

class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

class Failure<T> extends Result<T> {
  final String message;
  final int? code;
  final dynamic error;
  const Failure(this.message, {this.code, this.error});

  @override
  String toString() => 'Failure: $message${code != null ? ' (code: $code)' : ''}';
}
