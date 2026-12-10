import '../entities/doctor.dart';

enum DoctorSort {
  none,
  nameAsc,
  nameDesc,
  distanceAsc,
  distanceDesc,
  ratingDesc,
  reviewsDesc,
  experienceDesc,
  priceAsc,
  priceDesc,
}

/// Use case pur (fără I/O): căutare, filtrare pe serviciu și sortare.
/// API-ul nu trimite categoria medicului, deci o deducem din specialitate.
class FilterDoctors {
  const FilterDoctors();

  /// Prefixe de cuvinte din specialitate care corespund fiecărui serviciu.
  static const _serviceKeywords = <String, List<String>>{
    'tooth': ['dent', 'orthodont', 'tooth'],
    'eye': ['eye', 'ophthalm', 'optometr'],
    'lungs': ['lung', 'pulmon', 'respir'],
    'ear': ['ear', 'ent', 'otolaryng', 'audio'],
  };

  static bool matchesService(Doctor doctor, String serviceId) {
    final keywords = _serviceKeywords[serviceId] ?? [serviceId];
    final words = doctor.specialty.toLowerCase().split(RegExp(r'[^a-z]+'));
    return words.any((w) => keywords.any(w.startsWith));
  }

  List<Doctor> call(
    List<Doctor> doctors, {
    String query = '',
    String? serviceId,
    DoctorSort sort = DoctorSort.none,
  }) {
    final q = query.trim().toLowerCase();
    final result = doctors.where((d) {
      final okService = serviceId == null || matchesService(d, serviceId);
      final okQuery = q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.specialty.toLowerCase().contains(q) ||
          d.distance.toLowerCase().contains(q);
      return okService && okQuery;
    }).toList();

    String name(Doctor d) =>
        d.name.replaceFirst(RegExp(r'^Dr\.\s*'), '').toLowerCase();

    switch (sort) {
      case DoctorSort.none:
        break;
      case DoctorSort.nameAsc:
        result.sort((a, b) => name(a).compareTo(name(b)));
      case DoctorSort.nameDesc:
        result.sort((a, b) => name(b).compareTo(name(a)));
      case DoctorSort.distanceAsc:
        _sortBy(result, (d) => d.distanceMeters, descending: false);
      case DoctorSort.distanceDesc:
        _sortBy(result, (d) => d.distanceMeters, descending: true);
      case DoctorSort.ratingDesc:
        _sortBy(result, (d) => d.rating, descending: true);
      case DoctorSort.reviewsDesc:
        _sortBy(result, (d) => d.reviewsCount, descending: true);
      case DoctorSort.experienceDesc:
        _sortBy(result, (d) => d.experienceYears, descending: true);
      case DoctorSort.priceAsc:
        _sortBy(result, (d) => d.price, descending: false);
      case DoctorSort.priceDesc:
        _sortBy(result, (d) => d.price, descending: true);
    }
    return result;
  }

  /// Sortare stabilă după o valoare numerică; medicii fără valoare ajung la final.
  static void _sortBy(
    List<Doctor> list,
    num? Function(Doctor) value, {
    required bool descending,
  }) {
    final indexed = list.indexed.toList();
    indexed.sort((a, b) {
      final va = value(a.$2), vb = value(b.$2);
      if (va == null && vb == null) return a.$1.compareTo(b.$1);
      if (va == null) return 1;
      if (vb == null) return -1;
      final c = descending ? vb.compareTo(va) : va.compareTo(vb);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
    list
      ..clear()
      ..addAll(indexed.map((e) => e.$2));
  }
}
