import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../error/exceptions.dart';
import 'api_config.dart';

/// Client HTTP generic: face request-ul, verifică statusul și decodează JSON.
/// Aruncă doar excepțiile din core/error/exceptions.dart.
class ApiClient {
  ApiClient({
    http.Client? httpClient,
    this.baseUrl = ApiConfig.baseUrl,
    this.timeout = ApiConfig.timeout,
  }) : _http = httpClient ?? http.Client();

  final http.Client _http;
  final String baseUrl;
  final Duration timeout;

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? query,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);

    final http.Response response;
    try {
      response = await _http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(timeout);
    } on TimeoutException {
      throw const RequestTimeoutException();
    } on http.ClientException catch (e) {
      // Include și SocketException (fără internet / DNS) pe Android.
      throw NetworkException(e.message);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ServerException(response.statusCode, response.body);
    }

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const ParsingException('Expected a JSON object');
      }
      return decoded;
    } on FormatException catch (e) {
      throw ParsingException(e.message);
    }
  }

  void close() => _http.close();
}
