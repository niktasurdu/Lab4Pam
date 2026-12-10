import 'package:flutter_test/flutter_test.dart';
import 'package:lab4pam/domain/entities/doctor.dart';
import 'package:lab4pam/domain/usecases/filter_doctors.dart';

Doctor doc(String id, String name, String specialty, int? meters) => Doctor(
      id: id,
      name: name,
      specialty: specialty,
      distance: meters == null ? '' : '${meters}M from you',
      distanceMeters: meters,
      avatarUrl: '',
    );

void main() {
  const filter = FilterDoctors();
  final doctors = [
    doc('1', 'Dr. Emmly Lestiryno', 'General Practitioner', 500),
    doc('2', 'Dr. Sonja Litel', 'Dental Specialist', 753),
    doc('3', 'Dr. Ana Bivol', 'ENT Specialist', 120),
    doc('4', 'Dr. Ion Rusu', 'Ophthalmologist', null),
  ];

  test('search by name or specialty', () {
    expect(filter(doctors, query: 'sonja').single.id, '2');
    expect(filter(doctors, query: 'PRACTITIONER').single.id, '1');
    expect(filter(doctors, query: 'xyz'), isEmpty);
  });

  test('service filter maps specialty keywords', () {
    expect(filter(doctors, serviceId: 'tooth').single.id, '2');
    expect(filter(doctors, serviceId: 'ear').single.id, '3');
    expect(filter(doctors, serviceId: 'eye').single.id, '4');
    expect(filter(doctors, serviceId: 'lungs'), isEmpty);
  });

  test('"ent" does not match "dental"', () {
    expect(FilterDoctors.matchesService(doctors[1], 'ear'), isFalse);
  });

  test('sorting by rating, reviews, experience, price (missing values last)', () {
    Doctor rated(String id, {double? rating, int? reviews, int? exp, double? price}) =>
        Doctor(
          id: id,
          name: 'Dr. $id',
          specialty: 'Dentist',
          distance: '',
          distanceMeters: null,
          avatarUrl: '',
          rating: rating,
          reviewsCount: reviews,
          experienceYears: exp,
          price: price,
        );
    final list = [
      rated('a', rating: 4.5, reviews: 10, exp: 3, price: 80),
      rated('b'), // fără date suplimentare (ca medicii doar de la API)
      rated('c', rating: 5.0, reviews: 300, exp: 20, price: 50),
      rated('d', rating: 4.8, reviews: 120, exp: 9, price: 120),
    ];
    List<String> ids(DoctorSort s) => filter(list, sort: s).map((d) => d.id).toList();

    expect(ids(DoctorSort.ratingDesc), ['c', 'd', 'a', 'b']);
    expect(ids(DoctorSort.reviewsDesc), ['c', 'd', 'a', 'b']);
    expect(ids(DoctorSort.experienceDesc), ['c', 'd', 'a', 'b']);
    expect(ids(DoctorSort.priceAsc), ['c', 'a', 'd', 'b']);
    expect(ids(DoctorSort.priceDesc), ['d', 'a', 'c', 'b']);
  });

  test('sorting', () {
    expect(filter(doctors, sort: DoctorSort.nameAsc).map((d) => d.id),
        ['3', '1', '4', '2']);
    expect(filter(doctors, sort: DoctorSort.nameDesc).first.id, '2');
    expect(filter(doctors, sort: DoctorSort.distanceAsc).map((d) => d.id),
        ['3', '1', '2', '4']);
    expect(filter(doctors, sort: DoctorSort.distanceDesc).map((d) => d.id),
        ['2', '1', '3', '4']);
  });
}
