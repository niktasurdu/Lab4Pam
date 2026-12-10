import '../../domain/entities/appointment.dart';
import '../../domain/entities/doctor.dart';
import '../../domain/entities/health_service.dart';
import '../../domain/entities/home_feed.dart';
import '../../domain/entities/user_profile.dart';
import 'json_utils.dart';

// DTO-uri (Data Transfer Objects) pentru GET /feed.
// Fiecare are fromJson (deserializare), toJson (serializare)
// și toEntity (conversie spre entitatea din Domain).

class UserModel {
  const UserModel({
    required this.name,
    required this.greeting,
    required this.subtitle,
    required this.avatarUrl,
  });

  final String name;
  final String greeting;
  final String subtitle;
  final String avatarUrl;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        name: requireField<String>(json, 'name'),
        greeting: json['greeting'] as String? ?? '',
        subtitle: json['subtitle'] as String? ?? '',
        avatarUrl: json['avatarUrl'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'greeting': greeting,
        'subtitle': subtitle,
        'avatarUrl': avatarUrl,
      };

  UserProfile toEntity() => UserProfile(
      name: name, greeting: greeting, subtitle: subtitle, avatarUrl: avatarUrl);
}

class AppointmentDoctorModel {
  const AppointmentDoctorModel({
    required this.name,
    required this.specialty,
    required this.avatarUrl,
  });

  final String name;
  final String specialty;
  final String avatarUrl;

  factory AppointmentDoctorModel.fromJson(Map<String, dynamic> json) =>
      AppointmentDoctorModel(
        name: json['name'] as String? ?? '',
        specialty: json['specialty'] as String? ?? '',
        avatarUrl: json['avatarUrl'] as String? ?? '',
      );

  Map<String, dynamic> toJson() =>
      {'name': name, 'specialty': specialty, 'avatarUrl': avatarUrl};
}

class AppointmentModel {
  const AppointmentModel({
    required this.title,
    required this.date,
    required this.time,
    required this.doctor,
  });

  final String title;
  final String date;
  final String time;
  final AppointmentDoctorModel doctor;

  factory AppointmentModel.fromJson(Map<String, dynamic> json) =>
      AppointmentModel(
        title: json['title'] as String? ?? 'Appointment',
        date: json['date'] as String? ?? '',
        time: json['time'] as String? ?? '',
        doctor: AppointmentDoctorModel.fromJson(objectOrEmpty(json, 'doctor')),
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'date': date,
        'time': time,
        'doctor': doctor.toJson(),
      };

  Appointment toEntity() => Appointment(
        title: title,
        date: date,
        time: time,
        doctorName: doctor.name,
        doctorSpecialty: doctor.specialty,
        doctorAvatarUrl: doctor.avatarUrl,
      );
}

class HealthServiceModel {
  const HealthServiceModel({
    required this.id,
    required this.name,
    required this.iconUrl,
  });

  final String id;
  final String name;
  final String iconUrl;

  factory HealthServiceModel.fromJson(Map<String, dynamic> json) =>
      HealthServiceModel(
        id: requireField<String>(json, 'id'),
        name: requireField<String>(json, 'name'),
        iconUrl: json['iconUrl'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'iconUrl': iconUrl};

  HealthService toEntity() => HealthService(id: id, name: name, iconUrl: iconUrl);
}

/// Câmpurile suplimentare ale unui medic (nu vin de la API).
class DoctorExtrasModel {
  const DoctorExtrasModel({
    this.rating,
    this.reviews,
    this.experienceYears,
    this.price,
  });

  final double? rating;
  final int? reviews;
  final int? experienceYears;
  final double? price;

  factory DoctorExtrasModel.fromJson(Map<String, dynamic> json) =>
      DoctorExtrasModel(
        rating: (json['rating'] as num?)?.toDouble(),
        reviews: (json['reviews'] as num?)?.toInt(),
        experienceYears: (json['experienceYears'] as num?)?.toInt(),
        price: (json['price'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        if (rating != null) 'rating': rating,
        if (reviews != null) 'reviews': reviews,
        if (experienceYears != null) 'experienceYears': experienceYears,
        if (price != null) 'price': price,
      };
}

class DoctorModel {
  const DoctorModel({
    required this.id,
    required this.name,
    required this.specialty,
    required this.distance,
    required this.avatarUrl,
    required this.isFavorite,
    this.extras = const DoctorExtrasModel(),
  });

  final String id;
  final String name;
  final String specialty;
  final String distance;
  final String avatarUrl;
  final bool isFavorite;

  /// Gol pentru medicii de la API; completat din sursa locală.
  final DoctorExtrasModel extras;

  factory DoctorModel.fromJson(Map<String, dynamic> json) => DoctorModel(
        id: requireField<String>(json, 'id'),
        name: requireField<String>(json, 'name'),
        specialty: json['specialty'] as String? ?? '',
        distance: json['distance'] as String? ?? '',
        avatarUrl: json['avatarUrl'] as String? ?? '',
        isFavorite: json['isFavorite'] as bool? ?? false,
        extras: DoctorExtrasModel.fromJson(json),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'specialty': specialty,
        'distance': distance,
        'avatarUrl': avatarUrl,
        'isFavorite': isFavorite,
        ...extras.toJson(),
      };

  DoctorModel withExtras(DoctorExtrasModel value) => DoctorModel(
        id: id,
        name: name,
        specialty: specialty,
        distance: distance,
        avatarUrl: avatarUrl,
        isFavorite: isFavorite,
        extras: value,
      );

  /// Extrage distanța în metri din ex. "... - 500M from you" sau "1.2KM".
  static int? parseDistanceMeters(String text) {
    final match =
        RegExp(r'(\d+(?:[.,]\d+)?)\s*(KM|M)\b', caseSensitive: false)
            .allMatches(text)
            .lastOrNull;
    if (match == null) return null;
    final value = double.parse(match.group(1)!.replaceAll(',', '.'));
    final isKm = match.group(2)!.toUpperCase() == 'KM';
    return (isKm ? value * 1000 : value).round();
  }

  Doctor toEntity() => Doctor(
        id: id,
        name: name,
        specialty: specialty,
        distance: distance,
        distanceMeters: parseDistanceMeters(distance),
        avatarUrl: avatarUrl,
        isFavorite: isFavorite,
        rating: extras.rating,
        reviewsCount: extras.reviews,
        experienceYears: extras.experienceYears,
        price: extras.price,
      );
}

/// Răspunsul complet de la GET /feed.
class FeedResponseModel {
  const FeedResponseModel({
    required this.user,
    required this.hasUnreadNotifications,
    required this.searchHint,
    required this.appointment,
    required this.healthServices,
    required this.nearbyDoctors,
  });

  final UserModel user;
  final bool hasUnreadNotifications;
  final String searchHint;
  final AppointmentModel? appointment;
  final List<HealthServiceModel> healthServices;
  final List<DoctorModel> nearbyDoctors;

  factory FeedResponseModel.fromJson(Map<String, dynamic> json) {
    final appointment = json['appointment'];
    return FeedResponseModel(
      user: UserModel.fromJson(requireField<Map<String, dynamic>>(json, 'user')),
      hasUnreadNotifications:
          objectOrEmpty(json, 'notifications')['hasUnread'] as bool? ?? false,
      searchHint: objectOrEmpty(json, 'search')['hint'] as String? ?? 'Search',
      appointment: appointment is Map<String, dynamic>
          ? AppointmentModel.fromJson(appointment)
          : null,
      healthServices: listOfObjects(json, 'healthServices')
          .map(HealthServiceModel.fromJson)
          .toList(),
      nearbyDoctors:
          listOfObjects(json, 'nearbyDoctors').map(DoctorModel.fromJson).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'user': user.toJson(),
        'notifications': {'hasUnread': hasUnreadNotifications},
        'search': {'hint': searchHint},
        if (appointment != null) 'appointment': appointment!.toJson(),
        'healthServices': healthServices.map((e) => e.toJson()).toList(),
        'nearbyDoctors': nearbyDoctors.map((e) => e.toJson()).toList(),
      };

  HomeFeed toEntity() => HomeFeed(
        user: user.toEntity(),
        hasUnreadNotifications: hasUnreadNotifications,
        searchHint: searchHint,
        appointment: appointment?.toEntity(),
        services: healthServices.map((e) => e.toEntity()).toList(),
        doctors: nearbyDoctors.map((e) => e.toEntity()).toList(),
      );
}
