import 'feed_response_model.dart';
import 'json_utils.dart';

/// Conținutul fișierului assets/data/doctors_local.json:
/// - doctorExtras: rating / recenzii / experiență / preț pentru medicii de la API
/// - doctors: medici suplimentari, afișați după cei de la API
class LocalDoctorsModel {
  const LocalDoctorsModel({required this.extras, required this.doctors});

  final Map<String, DoctorExtrasModel> extras;
  final List<DoctorModel> doctors;

  factory LocalDoctorsModel.fromJson(Map<String, dynamic> json) {
    final extras = objectOrEmpty(json, 'doctorExtras');
    return LocalDoctorsModel(
      extras: {
        for (final e in extras.entries)
          if (e.value is Map<String, dynamic>)
            e.key: DoctorExtrasModel.fromJson(e.value as Map<String, dynamic>),
      },
      doctors: listOfObjects(json, 'doctors').map(DoctorModel.fromJson).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'doctorExtras': {for (final e in extras.entries) e.key: e.value.toJson()},
        'doctors': doctors.map((d) => d.toJson()).toList(),
      };
}
