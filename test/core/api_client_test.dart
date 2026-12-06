import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ai_native_starter/core/http/api_client.dart';
import 'package:ai_native_starter/core/http/api_exception.dart';

ApiClient clientReturning(int status, Object? body, {void Function(http.Request)? onRequest}) => ApiClient(
  baseUrl: 'https://api.test/v1',
  client: MockClient((req) async {
    onRequest?.call(req);
    return http.Response(body == null ? '' : jsonEncode(body), status);
  }),
);

void main() {
  test('returns decoded JSON and sends the bearer token', () async {
    late http.Request sent;
    final api = clientReturning(200, {'data': 1}, onRequest: (r) => sent = r)..token = 'abc';

    expect(await api.get('/me', query: {'a': '1'}), {'data': 1});
    expect(sent.url.toString(), 'https://api.test/v1/me?a=1');
    expect(sent.headers['Authorization'], 'Bearer abc');
    expect(sent.headers['Accept'], 'application/json');
  });

  test('validation errors become field messages', () async {
    final api = clientReturning(422, {
      'message': 'The given data was invalid.',
      'errors': {
        'email': ['The email has already been taken.'],
      },
    });

    await expectLater(
      api.post('/auth/register', body: {}),
      throwsA(
        isA<ApiException>()
            .having((e) => e.status, 'status', 422)
            .having((e) => e.fields['email'], 'email error', 'The email has already been taken.')
            .having((e) => e.message, 'message', 'The email has already been taken.'),
      ),
    );
  });

  test('falls back to a generic message when the server sends none', () async {
    final api = clientReturning(500, null);
    await expectLater(
      api.get('/countries'),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Something went wrong (500). Please try again.')),
    );
  });

  test('401 signs the user out only when a token was sent', () async {
    var calls = 0;
    final api = clientReturning(401, {'message': 'Unauthenticated.'})..onUnauthorized = () => calls++;

    await expectLater(api.get('/me'), throwsA(isA<ApiException>()));
    expect(calls, 0, reason: 'no token, nothing to forget');

    api.token = 'expired';
    await expectLater(api.get('/me'), throwsA(isA<ApiException>()));
    expect(calls, 1);
  });

  test('network failures get a readable message', () async {
    final api = ApiClient(baseUrl: 'https://api.test/v1', client: MockClient((_) async => throw http.ClientException('down')));
    await expectLater(
      api.get('/countries'),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Could not reach the server. Please try again.')),
    );
  });
}
