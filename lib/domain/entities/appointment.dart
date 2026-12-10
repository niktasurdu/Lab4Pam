import 'package:equatable/equatable.dart';

/// Programarea afișată pe cardul albastru din Home.
class Appointment extends Equatable {
  const Appointment({
    required this.title,
    required this.date,
    required this.time,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.doctorAvatarUrl,
  });

  final String title;
  final String date;
  final String time;
  final String doctorName;
  final String doctorSpecialty;
  final String doctorAvatarUrl;

  @override
  List<Object?> get props =>
      [title, date, time, doctorName, doctorSpecialty, doctorAvatarUrl];
}
