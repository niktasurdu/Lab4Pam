// Verifică fluxul real de date, fără UI:
//   ApiClient -> HealthRemoteDataSource -> HealthRepositoryImpl -> use case
//
// Rulare:  dart run tool/check_api.dart
// ignore_for_file: avoid_print
import 'dart:io';

import 'package:lab4pam/core/network/api_client.dart';
import 'package:lab4pam/data/datasources/health_local_data_source.dart';
import 'package:lab4pam/data/datasources/health_remote_data_source.dart';
import 'package:lab4pam/data/repositories/health_repository_impl.dart';
import 'package:lab4pam/domain/usecases/get_appointment_details.dart';
import 'package:lab4pam/domain/usecases/get_home_feed.dart';

Future<void> main() async {
  final client = ApiClient();
  final repository = HealthRepositoryImpl(
    HealthRemoteDataSourceImpl(client),
    HealthLocalDataSourceImpl((path) => File(path).readAsString()),
  );

  final feed = await GetHomeFeed(repository)();
  feed.when(
    ok: (f) {
      print('GET /feed OK');
      print('  user: ${f.user.greeting}');
      print('  services: ${f.services.map((s) => s.name).join(', ')}');
      for (final d in f.doctors) {
        print('  doctor: ${d.name} (${d.specialty}) - ${d.distanceMeters} m');
      }
    },
    err: (e) => print('GET /feed FAILED: ${e.runtimeType} ${e.message}'),
  );

  final details = await GetAppointmentDetails(repository)('doctor-001');
  details.when(
    ok: (d) => print('GET /feed/details OK\n'
        '  ${d.doctorName} @ ${d.clinic}, ${d.payment.formatted}\n'
        '  hours: ${d.timeSlots.map((s) => s.label).join(', ')}'),
    err: (e) => print('GET /feed/details FAILED: ${e.runtimeType} ${e.message}'),
  );

  client.close();
}
