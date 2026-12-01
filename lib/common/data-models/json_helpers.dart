/// Lenient readers for API JSON. The API sometimes sends numbers as strings
/// and omits optional fields, so every reader falls back instead of throwing.
library;

String jsonText(Object? value) => value?.toString().trim() ?? '';

/// Null when the value is missing or blank.
String? jsonTextOrNull(Object? value) {
  final text = jsonText(value);
  return text.isEmpty ? null : text;
}

int jsonInt(Object? value, [int fallback = 0]) {
  if (value is num) return value.toInt();
  return int.tryParse(jsonText(value)) ??
      double.tryParse(jsonText(value))?.toInt() ??
      fallback;
}

double jsonDouble(Object? value, [double fallback = 0]) {
  if (value is num) return value.toDouble();
  return double.tryParse(jsonText(value)) ?? fallback;
}

double? jsonDoubleOrNull(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(jsonText(value));
}

bool jsonBool(Object? value) =>
    value == true || jsonText(value).toLowerCase() == 'true';

/// Parsed in local time; null when missing or unparseable.
DateTime? jsonDate(Object? value) {
  final text = jsonText(value);
  return text.isEmpty ? null : DateTime.tryParse(text)?.toLocal();
}

Map<String, dynamic> jsonMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

/// Maps each JSON object in [value] with [parse]; skips anything else.
List<T> jsonList<T>(
  Object? value,
  T Function(Map<String, dynamic> json) parse,
) => value is List
    ? value
          .whereType<Map>()
          .map((m) => parse(Map<String, dynamic>.from(m)))
          .toList()
    : <T>[];

List<String> jsonStringList(Object? value) => value is List
    ? value.map(jsonText).where((s) => s.isNotEmpty).toList()
    : const [];

List<int> jsonIntList(Object? value) =>
    value is List ? value.map((v) => jsonInt(v)).toList() : const [];

Map<String, String> jsonStringMap(Object? value) => value is Map
    ? {
        for (final entry in value.entries)
          if (entry.value != null) entry.key.toString(): entry.value.toString(),
      }
    : const {};
