import '../../core/result.dart';
import '../entities/appointment.dart';
import '../entities/doctor.dart';
import '../repositories/health_repository.dart';

/// Use case: face o programare la medicul ales.
class BookAppointment {
  const BookAppointment(this._repository);
  final HealthRepository _repository;

  Future<Result<Appointment>> call({
    required Doctor doctor,
    required String date,
    required String time,
  }) =>
      _repository.bookAppointment(doctor: doctor, date: date, time: time);
}
