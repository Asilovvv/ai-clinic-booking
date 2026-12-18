/// What the server answered when a request failed. [statusCode] is 0 when it could not be reached.
class ApiException implements Exception {
  ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => message;
}
