import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import 'core/network/api_client.dart';
import 'data/datasources/health_local_data_source.dart';
import 'data/datasources/health_remote_data_source.dart';
import 'data/repositories/health_repository_impl.dart';
import 'domain/repositories/health_repository.dart';
import 'domain/usecases/book_appointment.dart';
import 'domain/usecases/get_appointment_details.dart';
import 'domain/usecases/get_home_feed.dart';

/// Injecție de dependențe (manuală): aici se leagă straturile între ele.
///
///   ApiClient -> HealthRemoteDataSource ┐
///   rootBundle -> HealthLocalDataSource ┴> HealthRepositoryImpl
///     -> use case-uri -> Cubit-uri (Presentation)
class AppDependencies {
  AppDependencies._(this.repository)
      : getHomeFeed = GetHomeFeed(repository),
        getAppointmentDetails = GetAppointmentDetails(repository),
        bookAppointment = BookAppointment(repository);

  factory AppDependencies.create({http.Client? httpClient}) {
    final remote = HealthRemoteDataSourceImpl(ApiClient(httpClient: httpClient));
    final local = HealthLocalDataSourceImpl(rootBundle.loadString);
    return AppDependencies._(HealthRepositoryImpl(remote, local));
  }

  /// Pentru teste: un repository fals, fără rețea.
  factory AppDependencies.withRepository(HealthRepository repository) =>
      AppDependencies._(repository);

  final HealthRepository repository;
  final GetHomeFeed getHomeFeed;
  final GetAppointmentDetails getAppointmentDetails;
  final BookAppointment bookAppointment;
}
