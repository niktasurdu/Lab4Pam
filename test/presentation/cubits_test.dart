import 'package:flutter_test/flutter_test.dart';
import 'package:lab4pam/core/error/failures.dart';
import 'package:lab4pam/domain/entities/home_feed.dart';
import 'package:lab4pam/domain/usecases/book_appointment.dart';
import 'package:lab4pam/domain/usecases/filter_doctors.dart';
import 'package:lab4pam/domain/usecases/get_appointment_details.dart';
import 'package:lab4pam/domain/usecases/get_home_feed.dart';
import 'package:lab4pam/presentation/cubits/details/details_cubit.dart';
import 'package:lab4pam/presentation/cubits/details/details_state.dart';
import 'package:lab4pam/presentation/cubits/home/home_cubit.dart';
import 'package:lab4pam/presentation/cubits/home/home_state.dart';

import '../fakes.dart';

void main() {
  group('HomeCubit', () {
    test('Loading -> Success', () async {
      final cubit = HomeCubit(getHomeFeed: GetHomeFeed(FakeHealthRepository()));
      expect(cubit.state.status, HomeStatus.loading);
      final states = <HomeStatus>[];
      final sub = cubit.stream.listen((s) => states.add(s.status));
      await cubit.load();
      await Future<void>.delayed(Duration.zero); // lasă stream-ul să livreze
      await sub.cancel();
      expect(states.last, HomeStatus.success);
      expect(cubit.state.visibleDoctors, hasLength(2));
    });

    test('Loading -> Error with message from Failure', () async {
      final repo = FakeHealthRepository(feedFailure: const TimeoutFailure());
      final cubit = HomeCubit(getHomeFeed: GetHomeFeed(repo));
      await cubit.load();
      expect(cubit.state.status, HomeStatus.error);
      expect(cubit.state.failure, isA<TimeoutFailure>());
    });

    test('Empty when the API returns no doctors', () async {
      final f = feedFixture();
      final empty = HomeFeed(
        user: f.user,
        hasUnreadNotifications: false,
        searchHint: '',
        appointment: null,
        services: f.services,
        doctors: const [],
      );
      final cubit =
          HomeCubit(getHomeFeed: GetHomeFeed(FakeHealthRepository(feed: empty)));
      await cubit.load();
      expect(cubit.state.status, HomeStatus.empty);
    });

    test('refresh failure keeps data and reports refreshError', () async {
      final repo = FakeHealthRepository();
      final cubit = HomeCubit(getHomeFeed: GetHomeFeed(repo));
      await cubit.load();
      repo.feedFailure = const NetworkFailure();
      await cubit.refresh();
      expect(cubit.state.status, HomeStatus.success);
      expect(cubit.state.doctors, hasLength(2));
      expect(cubit.state.refreshFailure, isA<NetworkFailure>());
    });

    test('search, service filter, sort and favorites', () async {
      final cubit = HomeCubit(getHomeFeed: GetHomeFeed(FakeHealthRepository()));
      await cubit.load();

      cubit.search('sonja');
      expect(cubit.state.visibleDoctors.single.id, 'doctor-002');
      cubit.clearFilters();

      cubit.selectService('tooth');
      expect(cubit.state.visibleDoctors.single.id, 'doctor-002');
      cubit.selectService('tooth');
      expect(cubit.state.visibleDoctors, hasLength(2));

      cubit.changeSort(DoctorSort.nameDesc);
      expect(cubit.state.visibleDoctors.first.id, 'doctor-002');

      cubit.toggleFavorite('doctor-001');
      expect(cubit.state.favorites.single.id, 'doctor-001');
      cubit.toggleFavorite('doctor-001');
      expect(cubit.state.favorites, isEmpty);
    });
  });

  group('DetailsCubit', () {
    test('loads details, preselects API slots and books', () async {
      final repo = FakeHealthRepository();
      final doctor = feedFixture().doctors.first;
      final cubit = DetailsCubit(
        doctor: doctor,
        getDetails: GetAppointmentDetails(repo),
        bookAppointment: BookAppointment(repo),
      );

      await cubit.load();
      expect(cubit.state.status, DetailsStatus.success);
      expect(cubit.state.selectedTime, '11.00 AM');
      expect(cubit.state.selectedDate, 'Sun 4');

      cubit.selectTime('12.00 PM');
      final appointment = await cubit.book();
      expect(appointment!.time, '12.00 PM');
      expect(appointment.doctorName, doctor.name);
      expect(cubit.state.bookingStatus, BookingStatus.booked);
    });
  });
}
