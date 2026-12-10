import '../../domain/entities/appointment_details.dart';
import 'json_utils.dart';

// DTO-uri pentru GET /feed/details.

class SlotModel {
  const SlotModel({required this.id, required this.label, required this.selected});

  final String id;
  final String label;
  final bool selected;

  factory SlotModel.fromJson(Map<String, dynamic> json) => SlotModel(
        id: requireField<String>(json, 'id'),
        label: requireField<String>(json, 'label'),
        selected: json['selected'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {'id': id, 'label': label, 'selected': selected};

  Slot toEntity() => Slot(id: id, label: label, selected: selected);
}

/// Secțiune cu titlu și sloturi ("workingHours", "date").
class SlotSectionModel {
  const SlotSectionModel({
    required this.title,
    required this.showAll,
    required this.slots,
  });

  final String title;
  final bool showAll;
  final List<SlotModel> slots;

  factory SlotSectionModel.fromJson(Map<String, dynamic> json, String fallback) =>
      SlotSectionModel(
        title: json['title'] as String? ?? fallback,
        showAll: json['showAll'] as bool? ?? false,
        slots: listOfObjects(json, 'slots').map(SlotModel.fromJson).toList(),
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'showAll': showAll,
        'slots': slots.map((e) => e.toJson()).toList(),
      };
}

class DetailsDoctorModel {
  const DetailsDoctorModel({
    required this.name,
    required this.clinic,
    required this.avatarUrl,
    required this.message,
    required this.call,
    required this.videoCall,
  });

  final String name;
  final String clinic;
  final String avatarUrl;
  final bool message;
  final bool call;
  final bool videoCall;

  factory DetailsDoctorModel.fromJson(Map<String, dynamic> json) {
    final actions = objectOrEmpty(json, 'actions');
    return DetailsDoctorModel(
      name: json['name'] as String? ?? '',
      clinic: json['clinic'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? '',
      message: actions['message'] as bool? ?? false,
      call: actions['call'] as bool? ?? false,
      videoCall: actions['videoCall'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'clinic': clinic,
        'avatarUrl': avatarUrl,
        'actions': {'message': message, 'call': call, 'videoCall': videoCall},
      };
}

class PaymentModel {
  const PaymentModel({
    required this.label,
    required this.amount,
    required this.currency,
    required this.formatted,
  });

  final String label;
  final double amount;
  final String currency;
  final String formatted;

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    final amount = (json['amount'] as num?)?.toDouble() ?? 0;
    final currency = json['currency'] as String? ?? 'USD';
    return PaymentModel(
      label: json['label'] as String? ?? 'Payment',
      amount: amount,
      currency: currency,
      formatted: json['formatted'] as String? ??
          '${amount.toStringAsFixed(2)} $currency',
    );
  }

  Map<String, dynamic> toJson() => {
        'label': label,
        'amount': amount,
        'currency': currency,
        'formatted': formatted,
      };

  Payment toEntity() => Payment(
      label: label, amount: amount, currency: currency, formatted: formatted);
}

class AppointmentDetailsModel {
  const AppointmentDetailsModel({
    required this.title,
    required this.doctor,
    required this.payment,
    required this.detailsTitle,
    required this.description,
    required this.workingHours,
    required this.date,
    required this.bookLabel,
    required this.bookEnabled,
  });

  final String title;
  final DetailsDoctorModel doctor;
  final PaymentModel payment;
  final String detailsTitle;
  final String description;
  final SlotSectionModel workingHours;
  final SlotSectionModel date;
  final String bookLabel;
  final bool bookEnabled;

  factory AppointmentDetailsModel.fromJson(Map<String, dynamic> json) {
    final details = objectOrEmpty(json, 'details');
    final book =
        objectOrEmpty(objectOrEmpty(json, 'actions'), 'bookAppointment');
    return AppointmentDetailsModel(
      title: json['title'] as String? ?? 'Appointment',
      doctor: DetailsDoctorModel.fromJson(
          requireField<Map<String, dynamic>>(json, 'doctor')),
      payment: PaymentModel.fromJson(objectOrEmpty(json, 'payment')),
      detailsTitle: details['title'] as String? ?? 'Details',
      description: details['description'] as String? ?? '',
      workingHours: SlotSectionModel.fromJson(
          objectOrEmpty(json, 'workingHours'), 'Working Hours'),
      date: SlotSectionModel.fromJson(objectOrEmpty(json, 'date'), 'Date'),
      bookLabel: book['label'] as String? ?? 'Book an Appointment',
      bookEnabled: book['enabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'doctor': doctor.toJson(),
        'payment': payment.toJson(),
        'details': {'title': detailsTitle, 'description': description},
        'workingHours': workingHours.toJson(),
        'date': date.toJson(),
        'actions': {
          'bookAppointment': {'label': bookLabel, 'enabled': bookEnabled},
        },
      };

  AppointmentDetails toEntity() => AppointmentDetails(
        title: title,
        doctorName: doctor.name,
        clinic: doctor.clinic,
        doctorAvatarUrl: doctor.avatarUrl,
        canMessage: doctor.message,
        canCall: doctor.call,
        canVideoCall: doctor.videoCall,
        payment: payment.toEntity(),
        detailsTitle: detailsTitle,
        description: description,
        workingHoursTitle: workingHours.title,
        timeSlots: workingHours.slots.map((e) => e.toEntity()).toList(),
        dateTitle: date.title,
        dateSlots: date.slots.map((e) => e.toEntity()).toList(),
        bookLabel: bookLabel,
        bookEnabled: bookEnabled,
      );
}
