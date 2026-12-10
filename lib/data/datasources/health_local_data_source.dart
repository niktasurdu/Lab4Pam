import 'dart:convert';

import '../../core/error/exceptions.dart';
import '../models/local_doctors_model.dart';

/// Funcție care citește un fișier text (în aplicație: rootBundle.loadString).
typedef TextLoader = Future<String> Function(String path);

/// Sursa de date locală: medici suplimentari dintr-un fișier JSON inclus în app.
abstract interface class HealthLocalDataSource {
  Future<LocalDoctorsModel> loadDoctors();
}

class HealthLocalDataSourceImpl implements HealthLocalDataSource {
  const HealthLocalDataSourceImpl(
    this._load, {
    this.path = 'assets/data/doctors_local.json',
  });

  final TextLoader _load;
  final String path;

  @override
  Future<LocalDoctorsModel> loadDoctors() async {
    final raw = await _load(path);
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) {
        throw const ParsingException('Expected a JSON object');
      }
      return LocalDoctorsModel.fromJson(json);
    } on FormatException catch (e) {
      throw ParsingException(e.message);
    }
  }
}
