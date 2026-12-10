import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';
import '../../../domain/entities/appointment_details.dart';

enum DetailsStatus { loading, success, error }

enum BookingStatus { idle, submitting, booked, failure }

class DetailsState extends Equatable {
  const DetailsState({
    this.status = DetailsStatus.loading,
    this.details,
    this.selectedTime,
    this.selectedDate,
    this.bookingStatus = BookingStatus.idle,
    this.failure,
  });

  final DetailsStatus status;
  final AppointmentDetails? details;
  final String? selectedTime;
  final String? selectedDate;
  final BookingStatus bookingStatus;
  final Failure? failure;

  bool get canBook =>
      details != null &&
      details!.bookEnabled &&
      selectedTime != null &&
      selectedDate != null &&
      bookingStatus != BookingStatus.submitting;

  DetailsState copyWith({
    DetailsStatus? status,
    AppointmentDetails? details,
    String? selectedTime,
    String? selectedDate,
    BookingStatus? bookingStatus,
    Failure? Function()? failure,
  }) {
    return DetailsState(
      status: status ?? this.status,
      details: details ?? this.details,
      selectedTime: selectedTime ?? this.selectedTime,
      selectedDate: selectedDate ?? this.selectedDate,
      bookingStatus: bookingStatus ?? this.bookingStatus,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props =>
      [status, details, selectedTime, selectedDate, bookingStatus, failure];
}
