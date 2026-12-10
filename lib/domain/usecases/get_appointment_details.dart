import '../../core/result.dart';
import '../entities/appointment_details.dart';
import '../repositories/health_repository.dart';

/// Use case: încarcă detaliile pentru programarea la un medic.
class GetAppointmentDetails {
  const GetAppointmentDetails(this._repository);
  final HealthRepository _repository;

  Future<Result<AppointmentDetails>> call(String doctorId) =>
      _repository.getAppointmentDetails(doctorId);
}
