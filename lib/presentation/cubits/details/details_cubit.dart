import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result.dart';
import '../../../domain/entities/appointment.dart';
import '../../../domain/entities/appointment_details.dart';
import '../../../domain/entities/doctor.dart';
import '../../../domain/usecases/book_appointment.dart';
import '../../../domain/usecases/get_appointment_details.dart';
import 'details_state.dart';

/// Starea ecranului de detalii: încărcare de la API, selecție oră/zi, programare.
class DetailsCubit extends Cubit<DetailsState> {
  DetailsCubit({
    required this.doctor,
    required this.getDetails,
    required this.bookAppointment,
  }) : super(const DetailsState());

  final Doctor doctor;
  final GetAppointmentDetails getDetails;
  final BookAppointment bookAppointment;

  Future<void> load() async {
    emit(state.copyWith(status: DetailsStatus.loading, failure: () => null));
    final result = await getDetails(doctor.id);
    switch (result) {
      case Ok(:final data):
        emit(state.copyWith(
          status: DetailsStatus.success,
          details: data,
          // Selecția implicită vine din câmpul "selected" al API-ului.
          selectedTime: _initial(data.timeSlots),
          selectedDate: _initial(data.dateSlots),
        ));
      case Err(:final failure):
        emit(state.copyWith(
          status: DetailsStatus.error,
          failure: () => failure,
        ));
    }
  }

  void selectTime(String label) => emit(
      state.copyWith(selectedTime: label, bookingStatus: BookingStatus.idle));

  void selectDate(String label) => emit(
      state.copyWith(selectedDate: label, bookingStatus: BookingStatus.idle));

  Future<Appointment?> book() async {
    if (!state.canBook) return null;
    emit(state.copyWith(bookingStatus: BookingStatus.submitting));
    final result = await bookAppointment(
      doctor: doctor,
      date: state.selectedDate!,
      time: state.selectedTime!,
    );
    switch (result) {
      case Ok(:final data):
        emit(state.copyWith(bookingStatus: BookingStatus.booked));
        return data;
      case Err():
        emit(state.copyWith(bookingStatus: BookingStatus.failure));
        return null;
    }
  }

  static String? _initial(List<Slot> slots) =>
      (slots.where((s) => s.selected).firstOrNull ?? slots.firstOrNull)?.label;
}
