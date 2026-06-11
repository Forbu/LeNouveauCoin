/// Domain-level API exception, surfacing backend error codes as
/// a friendly enum the UI can switch on.
class ApiException implements Exception {
  ApiException(this.kind, {this.message, this.status});
  final ApiErrorKind kind;
  final String? message;
  final int? status;

  @override
  String toString() => 'ApiException(${kind.name}, $status, $message)';
}

enum ApiErrorKind {
  network,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  validation,
  unknown,
}

ApiException mapDioError(Object e, {int? status}) {
  // 401 — token invalid / missing
  if (status == 401) return ApiException(ApiErrorKind.unauthorized, status: 401);
  if (status == 403) return ApiException(ApiErrorKind.forbidden, status: 403);
  if (status == 404) return ApiException(ApiErrorKind.notFound, status: 404);
  if (status == 409) return ApiException(ApiErrorKind.conflict, status: 409);
  if (status != null && status >= 400 && status < 500) {
    return ApiException(ApiErrorKind.validation, status: status);
  }
  return ApiException(ApiErrorKind.unknown, status: status);
}
