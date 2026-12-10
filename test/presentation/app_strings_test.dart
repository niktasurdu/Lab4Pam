import 'package:flutter_test/flutter_test.dart';
import 'package:lab4pam/core/error/failures.dart';
import 'package:lab4pam/domain/usecases/filter_doctors.dart';
import 'package:lab4pam/presentation/l10n/app_strings.dart';
import 'package:lab4pam/presentation/l10n/language_cubit.dart';

void main() {
  const en = AppStrings(AppLanguage.en);
  const ro = AppStrings(AppLanguage.ro);
  const ru = AppStrings(AppLanguage.ru);

  test('API texts stay as-is in English, translated in RO/RU', () {
    expect(en.greeting('Hi, Jonathan', 'Jonathan'), 'Hi, Jonathan');
    expect(ro.greeting('Hi, Jonathan', 'Jonathan'), 'Bună, Jonathan');
    expect(ru.greeting('Hi, Jonathan', 'Jonathan'), 'Привет, Jonathan');
    expect(ro.bookLabel('Book an Appointment'), 'Programează-te');
    expect(ru.service('tooth', 'Tooth'), 'Зубы');
    expect(ro.specialty('Dental Specialist'), 'Medic stomatolog');
    expect(ru.specialty('Unknown Specialty'), 'Unknown Specialty');
  });

  test('every sort option has a label in every language', () {
    for (final s in [en, ro, ru]) {
      final labels = DoctorSort.values.map(s.sortLabel).toSet();
      expect(labels, hasLength(DoctorSort.values.length));
    }
  });

  test('time is converted to 24h in RO/RU', () {
    expect(en.time('01.30 PM'), '01.30 PM');
    expect(ro.time('01.30 PM'), '13:30');
    expect(ru.time('08:00 AM - 10.30 AM'), '08:00 - 10:30');
    expect(ro.time('12.00 PM'), '12:00');
    expect(ro.time('12.15 AM'), '00:15');
  });

  test('dates and weekdays are translated', () {
    expect(ro.date('22 October, 2023'), '22 octombrie 2023');
    expect(ru.date('22 October, 2023'), '22 октября 2023');
    expect(ro.date('Sun 4'), 'Dum 4');
    expect(ru.date('Tue 6'), 'Вт 6');
    expect(en.date('Sun 4'), 'Sun 4');
  });

  test('distance and plurals', () {
    expect(ru.distance('Main St', 500, ''), 'Main St · 500 м от вас');
    expect(ro.distance('', 1200, ''), '1.2 km de tine');
    expect(en.distance('x', null, 'raw text'), 'raw text');
    expect(ru.reviews(1), '1 отзыв');
    expect(ru.reviews(3), '3 отзыва');
    expect(ru.reviews(11), '11 отзывов');
    expect(ru.years(21), 'опыт 21 год');
    expect(ro.years(1), '1 an exp.');
  });

  test('failures are translated', () {
    expect(ro.failure(const ServerFailure(503)), contains('503'));
    expect(ru.failure(const NetworkFailure()), startsWith('Нет подключения'));
  });
}
