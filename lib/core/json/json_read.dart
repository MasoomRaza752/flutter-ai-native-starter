/// Lenient readers for API JSON. The backend sometimes sends numbers as
/// strings and empty strings for "no value", so models read through these.
library;

double readDouble(Object? v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;

int readInt(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

/// `null` and `''` both become `null`.
String? readString(Object? v) => v == null || v == '' ? null : '$v';

Map<String, dynamic> asJsonMap(Object? v) => Map<String, dynamic>.from(v as Map);

List<T> readList<T>(Object? v, T Function(Map<String, dynamic>) parse) => [
  for (final e in (v as List? ?? const [])) parse(asJsonMap(e)),
];
