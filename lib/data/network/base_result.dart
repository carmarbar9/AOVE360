sealed class BaseResult<T> {
  const BaseResult();
}

class BaseResultSuccess<T> extends BaseResult<T> {
  final T data;

  const BaseResultSuccess(this.data);
}

class BaseResultError<T> extends BaseResult<T> {
  final String message;

  const BaseResultError(this.message);
}
