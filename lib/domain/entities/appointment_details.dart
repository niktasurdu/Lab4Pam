import 'package:equatable/equatable.dart';

/// Un slot selectabil (oră sau zi).
class Slot extends Equatable {
  const Slot({required this.id, required this.label, required this.selected});

  final String id;
  final String label;
  final bool selected;

  @override
  List<Object?> get props => [id, label, selected];
}

class Payment extends Equatable {
  const Payment({
    required this.label,
    required this.amount,
    required this.currency,
    required this.formatted,
  });

  final String label;
  final double amount;
  final String currency;
  final String formatted;

  @override
  List<Object?> get props => [label, amount, currency, formatted];
}

/// Pagina de detalii (răspunsul de la GET /feed/details).
class AppointmentDetails extends Equatable {
  const AppointmentDetails({
    required this.title,
    required this.doctorName,
    required this.clinic,
    required this.doctorAvatarUrl,
    required this.canMessage,
    required this.canCall,
    required this.canVideoCall,
    required this.payment,
    required this.detailsTitle,
    required this.description,
    required this.workingHoursTitle,
    required this.timeSlots,
    required this.dateTitle,
    required this.dateSlots,
    required this.bookLabel,
    required this.bookEnabled,
  });

  final String title;
  final String doctorName;
  final String clinic;
  final String doctorAvatarUrl;
  final bool canMessage;
  final bool canCall;
  final bool canVideoCall;
  final Payment payment;
  final String detailsTitle;
  final String description;
  final String workingHoursTitle;
  final List<Slot> timeSlots;
  final String dateTitle;
  final List<Slot> dateSlots;
  final String bookLabel;
  final bool bookEnabled;

  @override
  List<Object?> get props => [
        title,
        doctorName,
        clinic,
        doctorAvatarUrl,
        canMessage,
        canCall,
        canVideoCall,
        payment,
        detailsTitle,
        description,
        workingHoursTitle,
        timeSlots,
        dateTitle,
        dateSlots,
        bookLabel,
        bookEnabled,
      ];
}
