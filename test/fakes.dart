import 'package:lab4pam/core/error/failures.dart';
import 'package:lab4pam/core/result.dart';
import 'package:lab4pam/data/models/appointment_details_model.dart';
import 'package:lab4pam/data/models/feed_response_model.dart';
import 'package:lab4pam/domain/entities/appointment.dart';
import 'package:lab4pam/domain/entities/appointment_details.dart';
import 'package:lab4pam/domain/entities/doctor.dart';
import 'package:lab4pam/domain/entities/home_feed.dart';
import 'package:lab4pam/domain/repositories/health_repository.dart';

import 'helpers.dart';

HomeFeed feedFixture() =>
    FeedResponseModel.fromJson(fixtureJson('feed.json')).toEntity();

AppointmentDetails detailsFixture() =>
    AppointmentDetailsModel.fromJson(fixtureJson('details.json')).toEntity();

/// Repository fals pentru testele de Presentation (fără HTTP).
class FakeHealthRepository implements HealthRepository {
  FakeHealthRepository({this.feed, this.feedFailure});

  HomeFeed? feed;
  Failure? feedFailure;
  int feedCalls = 0;

  @override
  Future<Result<HomeFeed>> getHomeFeed() async {
    feedCalls++;
    if (feedFailure != null) return Err(feedFailure!);
    return Ok(feed ?? feedFixture());
  }

  @override
  Future<Result<AppointmentDetails>> getAppointmentDetails(String id) async =>
      Ok(detailsFixture());

  @override
  Future<Result<Appointment>> bookAppointment({
    required Doctor doctor,
    required String date,
    required String time,
  }) async =>
      Ok(Appointment(
        title: 'Appointment',
        date: date,
        time: time,
        doctorName: doctor.name,
        doctorSpecialty: doctor.specialty,
        doctorAvatarUrl: doctor.avatarUrl,
      ));
}
