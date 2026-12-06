import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../config/app_config.dart';
import 'api_exception.dart';

/// Thin transport for a JSON REST API with bearer-token auth.
///
/// It only knows how to send a request and turn failures into [ApiException].
/// Endpoints live in each feature's repository (`lib/features/*/data`).
class ApiClient {
  ApiClient({http.Client? client, String? baseUrl}) : _http = client ?? http.Client(), _baseUrl = baseUrl ?? AppConfig.apiUrl;

  final http.Client _http;
  final String _baseUrl;

  /// Bearer token of the signed-in user, or `null` when signed out.
  String? token;

  /// Called when the server rejects the current token (HTTP 401).
  void Function()? onUnauthorized;

  static const timeout = Duration(seconds: 30);

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$_baseUrl$path').replace(queryParameters: query?.isEmpty ?? true ? null : query);

  Future<dynamic> get(String path, {Map<String, String>? query}) => send('GET', path, query: query);

  Future<dynamic> post(String path, {Object? body}) => send('POST', path, body: body);

  Future<dynamic> delete(String path, {Object? body}) => send('DELETE', path, body: body);

  Future<dynamic> patch(String path, {Object? body}) => send('PATCH', path, body: body);

  Future<dynamic> send(String method, String path, {Object? body, Map<String, String>? query}) async {
    final req = http.Request(method, _uri(path, query))
      ..headers.addAll({
        'Accept': 'application/json',
        if (body != null) 'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      });
    if (body != null) req.body = jsonEncode(body);

    http.Response res;
    try {
      res = await http.Response.fromStream(await _http.send(req).timeout(timeout));
    } on SocketException {
      throw ApiException('No internet connection. Check your connection and try again.');
    } on TimeoutException {
      throw ApiException('The server took too long to answer. Please try again.');
    } on http.ClientException {
      throw ApiException('Could not reach the server. Please try again.');
    }

    final dynamic json = res.body.isEmpty ? null : _tryDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) return json;

    if (res.statusCode == 401 && token != null) onUnauthorized?.call();

    final fields = <String, String>{};
    if (json is Map && json['errors'] is Map) {
      (json['errors'] as Map).forEach((k, v) {
        if (v is List && v.isNotEmpty) fields['$k'] = '${v.first}';
      });
    }
    final message = fields.isNotEmpty
        ? fields.values.first
        : (json is Map && json['message'] is String && (json['message'] as String).isNotEmpty)
        ? json['message'] as String
        : 'Something went wrong (${res.statusCode}). Please try again.';
    throw ApiException(message, status: res.statusCode, fields: fields);
  }

  dynamic _tryDecode(String s) {
    try {
      return jsonDecode(s);
    } catch (_) {
      return null;
    }
  }
}
