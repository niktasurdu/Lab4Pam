import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result.dart';
import '../../../domain/entities/appointment.dart';
import '../../../domain/entities/doctor.dart';
import '../../../domain/usecases/filter_doctors.dart';
import '../../../domain/usecases/get_home_feed.dart';
import 'home_state.dart';

/// Presentation: știe doar de use case-uri, nu de HTTP sau JSON.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required this.getHomeFeed,
    this.filterDoctors = const FilterDoctors(),
  }) : super(const HomeState());

  final GetHomeFeed getHomeFeed;
  final FilterDoctors filterDoctors;
  bool _favoritesInitialized = false;

  /// Prima încărcare (sau Retry): ecran complet de Loading.
  Future<void> load() async {
    emit(state.copyWith(status: HomeStatus.loading, failure: () => null));
    await _fetch(isRefresh: false);
  }

  /// Pull-to-refresh: datele vechi rămân pe ecran până vin cele noi.
  Future<void> refresh() async {
    if (state.status != HomeStatus.success && state.status != HomeStatus.empty) {
      return load();
    }
    emit(state.copyWith(isRefreshing: true, refreshFailure: () => null));
    await _fetch(isRefresh: true);
  }

  Future<void> _fetch({required bool isRefresh}) async {
    final result = await getHomeFeed();
    switch (result) {
      case Ok(:final data):
        // Favoritele inițiale vin de la API, apoi le controlează utilizatorul.
        final favorites = _favoritesInitialized
            ? state.favoriteIds
            : {for (final d in data.doctors) if (d.isFavorite) d.id};
        _favoritesInitialized = true;
        final doctors = _applyFavorites(data.doctors, favorites);

        emit(_withFilters(state.copyWith(
          status: doctors.isEmpty ? HomeStatus.empty : HomeStatus.success,
          user: data.user,
          hasUnreadNotifications: data.hasUnreadNotifications,
          searchHint: data.searchHint,
          appointment: state.appointment ?? data.appointment,
          services: data.services,
          doctors: doctors,
          favoriteIds: favorites,
          isRefreshing: false,
        )));
      case Err(:final failure):
        emit(isRefresh
            ? state.copyWith(
                isRefreshing: false, refreshFailure: () => failure)
            : state.copyWith(
                status: HomeStatus.error, failure: () => failure));
    }
  }

  void search(String query) => emit(_withFilters(state.copyWith(query: query)));

  /// A doua apăsare pe același serviciu anulează filtrul.
  void selectService(String serviceId) {
    final next = state.selectedService == serviceId ? null : serviceId;
    emit(_withFilters(state.copyWith(selectedService: () => next)));
  }

  void changeSort(DoctorSort sort) =>
      emit(_withFilters(state.copyWith(sort: sort)));

  void clearFilters() => emit(_withFilters(state.copyWith(
        query: '',
        selectedService: () => null,
        sort: DoctorSort.none,
      )));

  void toggleFavorite(String doctorId) {
    final favorites = {...state.favoriteIds};
    if (!favorites.remove(doctorId)) favorites.add(doctorId);
    emit(_withFilters(state.copyWith(
      favoriteIds: favorites,
      doctors: _applyFavorites(state.doctors, favorites),
    )));
  }

  void markNotificationsRead() =>
      emit(state.copyWith(hasUnreadNotifications: false));

  void setAppointment(Appointment appointment) =>
      emit(state.copyWith(appointment: appointment));

  List<Doctor> _applyFavorites(List<Doctor> doctors, Set<String> favorites) =>
      [for (final d in doctors) d.copyWith(isFavorite: favorites.contains(d.id))];

  HomeState _withFilters(HomeState s) => s.copyWith(
        visibleDoctors: filterDoctors(
          s.doctors,
          query: s.query,
          serviceId: s.selectedService,
          sort: s.sort,
        ),
      );
}
