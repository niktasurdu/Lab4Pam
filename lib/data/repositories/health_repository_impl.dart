import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../core/result.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/entities/appointment_details.dart';
import '../../domain/entities/doctor.dart';
import '../../domain/entities/home_feed.dart';
import '../../domain/repositories/health_repository.dart';
import '../datasources/health_local_data_source.dart';
import '../datasources/health_remote_data_source.dart';
import '../models/feed_response_model.dart';
import '../models/local_doctors_model.dart';

/// Implementarea contractului din Domain.
/// Combină sursa remote (API, principală) cu cea locală (medici suplimentari),
/// transformă DTO -> Entity și excepții -> Failure.
class HealthRepositoryImpl implements HealthRepository {
  const HealthRepositoryImpl(this._remote, this._local);

  final HealthRemoteDataSource _remote;
  final HealthLocalDataSource _local;

  @override
  Future<Result<HomeFeed>> getHomeFeed() => _guard(() async {
        // API-ul e sursa principală: dacă el cade, întoarcem eroarea.
        final feed = await _remote.fetchFeed();
        final local = await _loadLocalOrNull();
        return _merge(feed, local).toEntity();
      });

  @override
  Future<Result<AppointmentDetails>> getAppointmentDetails(String doctorId) =>
      _guard(() async => (await _remote.fetchDetails(doctorId)).toEntity());

  /// API-ul variantei 2 are doar endpoint-uri GET (POST întoarce 404),
  /// așa că programarea se confirmă local. Dacă serverul ar oferi un
  /// endpoint POST, doar această metodă s-ar schimba.
  @override
  Future<Result<Appointment>> bookAppointment({
    required Doctor doctor,
    required String date,
    required String time,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return Ok(Appointment(
      title: 'Appointment',
      date: date,
      time: time,
      doctorName: doctor.name,
      doctorSpecialty: doctor.specialty,
      doctorAvatarUrl: doctor.avatarUrl,
    ));
  }

  /// Datele locale sunt opționale: dacă lipsesc, afișăm doar ce vine din API.
  Future<LocalDoctorsModel?> _loadLocalOrNull() async {
    try {
      return await _local.loadDoctors();
    } on Exception {
      return null;
    } on TypeError {
      return null;
    }
  }

  static FeedResponseModel _merge(
      FeedResponseModel feed, LocalDoctorsModel? local) {
    if (local == null) return feed;
    final apiIds = {for (final d in feed.nearbyDoctors) d.id};
    return FeedResponseModel(
      user: feed.user,
      hasUnreadNotifications: feed.hasUnreadNotifications,
      searchHint: feed.searchHint,
      appointment: feed.appointment,
      healthServices: feed.healthServices,
      nearbyDoctors: [
        for (final d in feed.nearbyDoctors)
          local.extras[d.id] == null ? d : d.withExtras(local.extras[d.id]!),
        ...local.doctors.where((d) => !apiIds.contains(d.id)),
      ],
    );
  }

  Future<Result<T>> _guard<T>(Future<T> Function() body) async {
    try {
      return Ok(await body());
    } on RequestTimeoutException {
      return const Err(TimeoutFailure());
    } on NetworkException {
      return const Err(NetworkFailure());
    } on ServerException catch (e) {
      return Err(ServerFailure(e.statusCode));
    } on ParsingException {
      return const Err(ParsingFailure());
    } on TypeError {
      // Un câmp JSON cu tip neașteptat (cast eșuat).
      return const Err(ParsingFailure());
    }
  }
}
