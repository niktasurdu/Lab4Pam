/// Excepții tehnice aruncate de stratul Data (ApiClient / data source).
/// Nu ies niciodată din stratul Data: repository-ul le transformă în Failure.
class ServerException implements Exception {
  const ServerException(this.statusCode, [this.body]);
  final int statusCode;
  final String? body;

  @override
  String toString() => 'ServerException($statusCode)';
}

class NetworkException implements Exception {
  const NetworkException([this.message]);
  final String? message;

  @override
  String toString() => 'NetworkException($message)';
}

class RequestTimeoutException implements Exception {
  const RequestTimeoutException();
}

class ParsingException implements Exception {
  const ParsingException(this.message);
  final String message;

  @override
  String toString() => 'ParsingException($message)';
}
