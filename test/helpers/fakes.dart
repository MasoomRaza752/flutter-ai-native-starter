import 'dart:convert';

import 'package:ai_native_starter/core/http/api_client.dart';
import 'package:ai_native_starter/core/http/api_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A fake backend: maps "METHOD /path" to (status, json body).
typedef Routes = Map<String, (int, Object?)>;

ApiClient fakeApi(Routes routes, {List<String>? log}) => ApiClient(
  baseUrl: 'https://api.test',
  client: MockClient((req) async {
    final key = '${req.method} ${req.url.path}';
    log?.add(key);
    final hit = routes[key];
    if (hit == null) return http.Response(jsonEncode({'message': 'No route for $key'}), 404);
    return http.Response(hit.$2 == null ? '' : jsonEncode(hit.$2), hit.$1);
  }),
);

ProviderContainer containerWith(ApiClient api) => ProviderContainer(overrides: [apiClientProvider.overrideWithValue(api)]);

Map<String, Object?> taskJson(int id, {bool completed = false}) => {
  'id': id,
  'userId': 1,
  'title': 'Task $id',
  'completed': completed,
};
