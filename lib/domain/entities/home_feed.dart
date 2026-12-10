import 'package:equatable/equatable.dart';

import 'appointment.dart';
import 'doctor.dart';
import 'health_service.dart';
import 'user_profile.dart';

/// Tot ce afișează ecranul Home (răspunsul de la GET /feed).
class HomeFeed extends Equatable {
  const HomeFeed({
    required this.user,
    required this.hasUnreadNotifications,
    required this.searchHint,
    required this.appointment,
    required this.services,
    required this.doctors,
  });

  final UserProfile user;
  final bool hasUnreadNotifications;
  final String searchHint;
  final Appointment? appointment;
  final List<HealthService> services;
  final List<Doctor> doctors;

  @override
  List<Object?> get props =>
      [user, hasUnreadNotifications, searchHint, appointment, services, doctors];
}
