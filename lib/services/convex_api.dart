import 'dart:convert';

import 'package:http/http.dart' as http;

class ConvexApi {
  ConvexApi({
    this.baseUrl = 'http://127.0.0.1:3210',
  });

  final String baseUrl;

  Future<Map<String, dynamic>> query(String path, Map<String, dynamic> args) {
    return _call('query', path, args);
  }

  Future<Map<String, dynamic>> mutation(
    String path,
    Map<String, dynamic> args,
  ) {
    return _call('mutation', path, args);
  }

  Future<Map<String, dynamic>> action(String path, Map<String, dynamic> args) {
    return _call('action', path, args);
  }

  Future<Map<String, dynamic>> _call(
    String type,
    String path,
    Map<String, dynamic> args,
  ) async {
    final uri = Uri.parse('$baseUrl/api/$type');
    final response = await http.post(
      uri,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'path': path, 'args': args, 'format': 'json'}),
    );

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (decoded['status'] == 'success') {
      return decoded['value'] as Map<String, dynamic>;
    }

    final message = decoded['errorMessage'] ?? 'Convex request failed.';
    throw ConvexApiException(message.toString());
  }
}

class ConvexApiException implements Exception {
  ConvexApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
