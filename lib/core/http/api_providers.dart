import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

/// The single [ApiClient] for the app. Override it in tests with a client
/// built on `http/testing.dart`'s `MockClient`.
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
