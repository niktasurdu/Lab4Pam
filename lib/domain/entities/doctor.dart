import 'package:equatable/equatable.dart';

class Doctor extends Equatable {
  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.distance,
    required this.distanceMeters,
    required this.avatarUrl,
    this.isFavorite = false,
    this.rating,
    this.reviewsCount,
    this.experienceYears,
    this.price,
  });

  final String id;
  final String name;
  final String specialty;

  /// Textul original, ex. "3167 Durgan Shores - 500M from you".
  final String distance;

  /// Distanța extrasă din text, folosită la sortare (null dacă lipsește).
  final int? distanceMeters;
  final String avatarUrl;
  final bool isFavorite;

  // Câmpuri opționale: API-ul nu le trimite, vin din sursa de date locală.
  final double? rating;
  final int? reviewsCount;
  final int? experienceYears;

  /// Prețul consultației în USD.
  final double? price;

  /// Adresa fără partea "- 500M from you".
  String get address => distance.split(' - ').first.trim();

  Doctor copyWith({bool? isFavorite}) => Doctor(
        id: id,
        name: name,
        specialty: specialty,
        distance: distance,
        distanceMeters: distanceMeters,
        avatarUrl: avatarUrl,
        isFavorite: isFavorite ?? this.isFavorite,
        rating: rating,
        reviewsCount: reviewsCount,
        experienceYears: experienceYears,
        price: price,
      );

  @override
  List<Object?> get props => [
        id,
        name,
        specialty,
        distance,
        distanceMeters,
        avatarUrl,
        isFavorite,
        rating,
        reviewsCount,
        experienceYears,
        price,
      ];
}
