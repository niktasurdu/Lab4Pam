import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';
import '../../../domain/entities/appointment.dart';
import '../../../domain/entities/doctor.dart';
import '../../../domain/entities/health_service.dart';
import '../../../domain/entities/user_profile.dart';
import '../../../domain/usecases/filter_doctors.dart';

enum HomeStatus { loading, success, empty, error }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.loading,
    this.user,
    this.hasUnreadNotifications = false,
    this.searchHint = 'Search',
    this.appointment,
    this.services = const [],
    this.doctors = const [],
    this.visibleDoctors = const [],
    this.favoriteIds = const {},
    this.query = '',
    this.selectedService,
    this.sort = DoctorSort.none,
    this.failure,
    this.isRefreshing = false,
    this.refreshFailure,
  });

  final HomeStatus status;
  final UserProfile? user;
  final bool hasUnreadNotifications;
  final String searchHint;
  final Appointment? appointment;
  final List<HealthService> services;

  /// Toți medicii primiți de la API (cu favoritele aplicate).
  final List<Doctor> doctors;

  /// Medicii după căutare + filtru + sortare (calculați de FilterDoctors).
  final List<Doctor> visibleDoctors;
  final Set<String> favoriteIds;
  final String query;
  final String? selectedService;
  final DoctorSort sort;

  /// Eroarea care a dus la starea Error.
  final Failure? failure;

  /// Pull-to-refresh în desfășurare (conținutul rămâne vizibil).
  final bool isRefreshing;

  /// Eroare la refresh, când avem deja date afișate (arătată ca SnackBar).
  final Failure? refreshFailure;

  List<Doctor> get favorites => doctors.where((d) => d.isFavorite).toList();

  Doctor? doctorById(String id) {
    for (final d in doctors) {
      if (d.id == id) return d;
    }
    return null;
  }

  HomeState copyWith({
    HomeStatus? status,
    UserProfile? user,
    bool? hasUnreadNotifications,
    String? searchHint,
    Appointment? appointment,
    List<HealthService>? services,
    List<Doctor>? doctors,
    List<Doctor>? visibleDoctors,
    Set<String>? favoriteIds,
    String? query,
    String? Function()? selectedService,
    DoctorSort? sort,
    Failure? Function()? failure,
    bool? isRefreshing,
    Failure? Function()? refreshFailure,
  }) {
    return HomeState(
      status: status ?? this.status,
      user: user ?? this.user,
      hasUnreadNotifications:
          hasUnreadNotifications ?? this.hasUnreadNotifications,
      searchHint: searchHint ?? this.searchHint,
      appointment: appointment ?? this.appointment,
      services: services ?? this.services,
      doctors: doctors ?? this.doctors,
      visibleDoctors: visibleDoctors ?? this.visibleDoctors,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      query: query ?? this.query,
      selectedService:
          selectedService != null ? selectedService() : this.selectedService,
      sort: sort ?? this.sort,
      failure: failure != null ? failure() : this.failure,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      refreshFailure:
          refreshFailure != null ? refreshFailure() : this.refreshFailure,
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        hasUnreadNotifications,
        searchHint,
        appointment,
        services,
        doctors,
        visibleDoctors,
        favoriteIds,
        query,
        selectedService,
        sort,
        failure,
        isRefreshing,
        refreshFailure,
      ];
}
