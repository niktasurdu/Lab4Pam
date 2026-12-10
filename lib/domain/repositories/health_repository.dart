import '../../core/result.dart';
import '../entities/appointment.dart';
import '../entities/appointment_details.dart';
import '../entities/doctor.dart';
import '../entities/home_feed.dart';

/// Contractul de date al aplicației (Domain).
/// Domain știe DOAR de această interfață; implementarea (HTTP, JSON)
/// este în stratul Data: HealthRepositoryImpl.
abstract interface class HealthRepository {
  Future<Result<HomeFeed>> getHomeFeed();

  Future<Result<AppointmentDetails>> getAppointmentDetails(String doctorId);

  Future<Result<Appointment>> bookAppointment({
    required Doctor doctor,
    required String date,
    required String time,
  });
}
