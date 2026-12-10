import 'package:flutter_test/flutter_test.dart';
import 'package:lab4pam/core/error/exceptions.dart';
import 'package:lab4pam/data/models/appointment_details_model.dart';
import 'package:lab4pam/data/models/feed_response_model.dart';

import '../helpers.dart';

void main() {
  group('FeedResponseModel', () {
    test('fromJson parses the real /feed response', () {
      final model = FeedResponseModel.fromJson(fixtureJson('feed.json'));
      expect(model.user.name, 'Jonathan');
      expect(model.hasUnreadNotifications, isTrue);
      expect(model.searchHint, 'Search something');
      expect(model.appointment!.doctor.name, 'Dr. Richar Kandowen');
      expect(model.healthServices.map((s) => s.id),
          ['tooth', 'eye', 'lungs', 'ear']);
      expect(model.nearbyDoctors, hasLength(2));
    });

    test('toJson -> fromJson round trip keeps the data', () {
      final original = FeedResponseModel.fromJson(fixtureJson('feed.json'));
      final copy = FeedResponseModel.fromJson(original.toJson());
      expect(copy.toEntity(), original.toEntity());
    });

    test('toEntity parses distance in meters', () {
      final feed = FeedResponseModel.fromJson(fixtureJson('feed.json')).toEntity();
      expect(feed.doctors.map((d) => d.distanceMeters), [500, 753]);
    });

    test('missing required field throws ParsingException', () {
      expect(() => FeedResponseModel.fromJson({'nearbyDoctors': []}),
          throwsA(isA<ParsingException>()));
    });
  });

  test('parseDistanceMeters handles M, KM and missing values', () {
    expect(DoctorModel.parseDistanceMeters('Street 1 - 500M from you'), 500);
    expect(DoctorModel.parseDistanceMeters('12 Main St - 1.2KM from you'), 1200);
    expect(DoctorModel.parseDistanceMeters('somewhere'), isNull);
  });

  group('AppointmentDetailsModel', () {
    test('fromJson parses the real /feed/details response', () {
      final d =
          AppointmentDetailsModel.fromJson(fixtureJson('details.json')).toEntity();
      expect(d.doctorName, 'Dr.Upul');
      expect(d.clinic, 'Denteeth');
      expect(d.payment.formatted, '\$120.00');
      expect(d.timeSlots.map((s) => s.label),
          ['10.00 AM', '11.00 AM', '12.00 PM']);
      expect(d.timeSlots.singleWhere((s) => s.selected).id, '11am');
      expect(d.dateSlots.singleWhere((s) => s.selected).label, 'Sun 4');
      expect(d.bookLabel, 'Book an Appointment');
      expect(d.canVideoCall, isTrue);
    });

    test('toJson -> fromJson round trip keeps the data', () {
      final original = AppointmentDetailsModel.fromJson(fixtureJson('details.json'));
      final copy = AppointmentDetailsModel.fromJson(original.toJson());
      expect(copy.toEntity(), original.toEntity());
    });
  });
}
