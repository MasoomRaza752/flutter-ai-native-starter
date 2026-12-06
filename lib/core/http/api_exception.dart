/// An error the user can read. [fields] holds per-field validation messages
/// (HTTP 422), keyed by the API field name.
class ApiException implements Exception {
  ApiException(this.message, {this.status = 0, this.fields = const {}});

  final String message;
  final int status;
  final Map<String, String> fields;

  bool get isNotFound => status == 404;

  @override
  String toString() => message;
}
