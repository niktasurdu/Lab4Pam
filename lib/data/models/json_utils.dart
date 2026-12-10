import '../../core/error/exceptions.dart';

/// Funcții mici pentru citirea sigură a câmpurilor din JSON.
/// Un câmp obligatoriu lipsă sau de tip greșit -> ParsingException.

T requireField<T>(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is T) return value;
  throw ParsingException(
      'Field "$key" expected $T but got ${value.runtimeType}');
}

Map<String, dynamic> objectOrEmpty(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value is Map<String, dynamic> ? value : const {};
}

List<Map<String, dynamic>> listOfObjects(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return const [];
  if (value is! List) {
    throw ParsingException('Field "$key" expected a list');
  }
  return value.whereType<Map<String, dynamic>>().toList();
}
