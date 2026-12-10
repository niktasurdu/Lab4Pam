import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error/failures.dart';
import '../../domain/usecases/filter_doctors.dart';
import 'language_cubit.dart';

/// Acces la texte:  context.l10n în build(), context.l10nRead în callback-uri.
extension AppStringsContext on BuildContext {
  AppStrings get l10n => AppStrings(watch<LanguageCubit>().state);
  AppStrings get l10nRead => AppStrings(read<LanguageCubit>().state);
}

/// Toate textele interfeței în engleză, română și rusă.
///
/// Textele care vin de la API (salut, titluri de secțiuni etc.) sunt în engleză:
/// în engleză le afișăm exact cum vin, în RO/RU le traducem.
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  String _t(String en, String ro, String ru) => switch (language) {
        AppLanguage.en => en,
        AppLanguage.ro => ro,
        AppLanguage.ru => ru,
      };

  /// Text de la API în engleză, tradus doar în RO/RU.
  String _api(String apiText, String ro, String ru) =>
      _t(apiText, ro, ru);

  // ---------- Home ----------
  String greeting(String apiText, String name) =>
      _api(apiText, 'Bună, $name', 'Привет, $name');
  String subtitle(String apiText) =>
      _api(apiText, 'Să fii mereu sănătos!', 'Будьте всегда здоровы!');
  String searchHint(String apiText) =>
      _api(apiText, 'Caută ceva', 'Поиск');
  String get notifications => _t('Notifications', 'Notificări', 'Уведомления');
  String get noNewNotifications =>
      _t('No new notifications', 'Nicio notificare nouă', 'Нет новых уведомлений');
  String get languageLabel => _t('Language', 'Limba', 'Язык');
  String get healthServices =>
      _t('Health Services', 'Servicii medicale', 'Медицинские услуги');
  String get showAll => _t('Show all', 'Toate', 'Все');
  String nearbyDoctors(int n) =>
      _t('Nearby Doctors ($n)', 'Medici în apropiere ($n)', 'Врачи рядом ($n)');
  String get clear => _t('Clear', 'Șterge', 'Очистить');

  // ---------- Sortare ----------
  String get sort => _t('Sort', 'Sortare', 'Сортировка');
  String sortLabel(DoctorSort s) => switch (s) {
        DoctorSort.none => _t('Default', 'Implicit', 'По умолчанию'),
        DoctorSort.nameAsc => _t('Name (A-Z)', 'Nume (A-Z)', 'Имя (А-Я)'),
        DoctorSort.nameDesc => _t('Name (Z-A)', 'Nume (Z-A)', 'Имя (Я-А)'),
        DoctorSort.distanceAsc => _t('Nearest', 'Cei mai apropiați', 'Ближайшие'),
        DoctorSort.distanceDesc =>
          _t('Farthest', 'Cei mai îndepărtați', 'Самые дальние'),
        DoctorSort.ratingDesc =>
          _t('Top rated', 'Rating maxim', 'Высокий рейтинг'),
        DoctorSort.reviewsDesc =>
          _t('Most reviews', 'Cele mai multe recenzii', 'Больше отзывов'),
        DoctorSort.experienceDesc =>
          _t('Most experienced', 'Cea mai mare experiență', 'Больший опыт'),
        DoctorSort.priceAsc =>
          _t('Price: low to high', 'Preț crescător', 'Цена: по возрастанию'),
        DoctorSort.priceDesc =>
          _t('Price: high to low', 'Preț descrescător', 'Цена: по убыванию'),
      };

  // ---------- Stări ----------
  String get loading => _t('Loading data...', 'Se încarcă datele...', 'Загрузка данных...');
  String get loadingFromServer => _t(
        'Loading data from server...\nThe first request can take up to a minute.',
        'Se încarcă datele de pe server...\nPrima cerere poate dura până la un minut.',
        'Загрузка данных с сервера...\nПервый запрос может занять до минуты.',
      );
  String get loadingDetails => _t('Loading appointment details...',
      'Se încarcă detaliile programării...', 'Загрузка деталей записи...');
  String get somethingWentWrong =>
      _t('Something went wrong', 'Ceva n-a mers bine', 'Что-то пошло не так');
  String get retry => _t('Retry', 'Reîncearcă', 'Повторить');
  String get reload => _t('Reload', 'Reîncarcă', 'Обновить');
  String get noDoctorsYet =>
      _t('No doctors yet', 'Niciun medic încă', 'Пока нет врачей');
  String get serverReturnedNoDoctors => _t('The server returned no doctors.',
      'Serverul nu a returnat niciun medic.', 'Сервер не вернул ни одного врача.');
  String get noDoctorsFound =>
      _t('No doctors found', 'Nu s-a găsit niciun medic', 'Врачи не найдены');
  String get tryAnotherSearch => _t('Try another search term or service.',
      'Încearcă alt cuvânt sau alt serviciu.', 'Попробуйте другой запрос или услугу.');
  String get clearFilters =>
      _t('Clear filters', 'Șterge filtrele', 'Сбросить фильтры');

  String failure(Failure f) => switch (f) {
        NetworkFailure() => _t(
            'No internet connection. Check your network and try again.',
            'Nu există conexiune la internet. Verifică rețeaua și încearcă din nou.',
            'Нет подключения к интернету. Проверьте сеть и попробуйте снова.'),
        TimeoutFailure() => _t(
            'The server took too long to respond. Please try again.',
            'Serverul a răspuns prea greu. Încearcă din nou.',
            'Сервер слишком долго не отвечает. Попробуйте снова.'),
        ServerFailure(:final statusCode) => _t(
            'Server error ($statusCode). Please try again later.',
            'Eroare de server ($statusCode). Încearcă mai târziu.',
            'Ошибка сервера ($statusCode). Попробуйте позже.'),
        ParsingFailure() => _t(
            'Received unexpected data from the server.',
            'Serverul a trimis date neașteptate.',
            'Сервер прислал неожиданные данные.'),
      };

  // ---------- Favorite ----------
  String get addToFavorites =>
      _t('Add to favorites', 'Adaugă la favorite', 'Добавить в избранное');
  String get removeFromFavorites =>
      _t('Remove from favorites', 'Elimină din favorite', 'Удалить из избранного');
  String get favoriteDoctors =>
      _t('Favorite Doctors', 'Medici favoriți', 'Избранные врачи');
  String get noFavoritesYet =>
      _t('No favorites yet', 'Niciun favorit încă', 'Пока нет избранных');
  String get noFavoritesMessage => _t(
      'Tap the heart on a doctor to save them here.',
      'Apasă inimioara unui medic ca să-l salvezi aici.',
      'Нажмите на сердечко врача, чтобы сохранить его здесь.');
  String get browseDoctors =>
      _t('Browse doctors', 'Vezi medicii', 'Смотреть врачей');

  // ---------- Navigare ----------
  String get home => _t('Home', 'Acasă', 'Главная');
  String get favorites => _t('Favorites', 'Favorite', 'Избранное');

  // ---------- Detalii ----------
  String appointmentTitle(String apiText) =>
      _api(apiText, 'Programare', 'Запись');
  String paymentLabel(String apiText) => _api(apiText, 'Plată', 'Оплата');
  String detailsTitle(String apiText) => _api(apiText, 'Detalii', 'Подробности');
  String workingHoursTitle(String apiText) =>
      _api(apiText, 'Program de lucru', 'Часы работы');
  String dateTitle(String apiText) => _api(apiText, 'Data', 'Дата');
  String bookLabel(String apiText) =>
      _api(apiText, 'Programează-te', 'Записаться на приём');
  String get message => _t('Message', 'Mesaj', 'Сообщение');
  String get call => _t('Call', 'Apel', 'Звонок');
  String get videoCall => _t('Video call', 'Apel video', 'Видеозвонок');
  String notAvailable(String action) => _t(
      '$action is not available in this demo',
      '$action nu este disponibil în această versiune demo',
      '$action недоступен в этой демо-версии');
  String get doctorNotFound =>
      _t('Doctor not found', 'Medicul nu a fost găsit', 'Врач не найден');
  String get doctorNotFoundMessage => _t('This doctor is no longer available.',
      'Acest medic nu mai este disponibil.', 'Этот врач больше недоступен.');
  String get bookingFailed => _t('Booking failed, please try again',
      'Programarea a eșuat, încearcă din nou', 'Не удалось записаться, попробуйте снова');
  String booked(String doctor, String date, String time) => _t(
      'Booked $doctor on $date at $time',
      'Programat la $doctor pe $date, ora $time',
      'Вы записаны к $doctor: $date, $time');

  // ---------- Date despre medic ----------
  String service(String id, String apiName) => switch (id) {
        'tooth' => _api(apiName, 'Dinți', 'Зубы'),
        'eye' => _api(apiName, 'Ochi', 'Глаза'),
        'lungs' => _api(apiName, 'Plămâni', 'Лёгкие'),
        'ear' => _api(apiName, 'Urechi', 'Уши'),
        _ => apiName,
      };

  static const _specialties = <String, (String, String)>{
    'General Practitioner': ('Medic de familie', 'Терапевт'),
    'Dental Specialist': ('Medic stomatolog', 'Стоматолог'),
    'Dental Surgeon': ('Chirurg stomatolog', 'Хирург-стоматолог'),
    'Dentist': ('Stomatolog', 'Стоматолог'),
    'Orthodontist': ('Ortodont', 'Ортодонт'),
    'Child Specialist': ('Medic pediatru', 'Детский врач'),
    'Pediatrician': ('Pediatru', 'Педиатр'),
    'Ophthalmologist': ('Oftalmolog', 'Офтальмолог'),
    'Optometrist': ('Optometrist', 'Оптометрист'),
    'Pulmonologist': ('Pneumolog', 'Пульмонолог'),
    'ENT Specialist': ('Medic ORL', 'ЛОР-врач'),
    'Otolaryngologist': ('Otorinolaringolog', 'Отоларинголог'),
    'Cardiologist': ('Cardiolog', 'Кардиолог'),
    'Dermatologist': ('Dermatolog', 'Дерматолог'),
  };

  String specialty(String apiText) {
    final tr = _specialties[apiText];
    return tr == null ? apiText : _api(apiText, tr.$1, tr.$2);
  }

  /// "3167 Durgan Shores - 500M from you" -> adresa + distanța tradusă.
  String distance(String address, int? meters, String raw) {
    if (meters == null) return raw;
    final value = meters >= 1000
        ? '${(meters / 1000).toStringAsFixed(1)} ${_t('km', 'km', 'км')}'
        : '$meters ${_t('m', 'm', 'м')}';
    final from = _t('$value from you', '$value de tine', '$value от вас');
    return address.isEmpty ? from : '$address · $from';
  }

  String reviews(int n) => _t(
        '$n ${n == 1 ? 'review' : 'reviews'}',
        '$n ${n == 1 ? 'recenzie' : 'recenzii'}',
        '$n ${_ruPlural(n, 'отзыв', 'отзыва', 'отзывов')}',
      );

  String years(int n) => _t(
        '$n ${n == 1 ? 'yr' : 'yrs'} exp.',
        '$n ${n == 1 ? 'an' : 'ani'} exp.',
        'опыт $n ${_ruPlural(n, 'год', 'года', 'лет')}',
      );

  static String _ruPlural(int n, String one, String few, String many) {
    final mod10 = n % 10, mod100 = n % 100;
    if (mod10 == 1 && mod100 != 11) return one;
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return few;
    return many;
  }

  // ---------- Date calendaristice și ore ----------
  static const _months = <String, (String, String)>{
    'January': ('ianuarie', 'января'),
    'February': ('februarie', 'февраля'),
    'March': ('martie', 'марта'),
    'April': ('aprilie', 'апреля'),
    'May': ('mai', 'мая'),
    'June': ('iunie', 'июня'),
    'July': ('iulie', 'июля'),
    'August': ('august', 'августа'),
    'September': ('septembrie', 'сентября'),
    'October': ('octombrie', 'октября'),
    'November': ('noiembrie', 'ноября'),
    'December': ('decembrie', 'декабря'),
  };

  static const _weekdays = <String, (String, String)>{
    'Mon': ('Lun', 'Пн'),
    'Tue': ('Mar', 'Вт'),
    'Wed': ('Mie', 'Ср'),
    'Thu': ('Joi', 'Чт'),
    'Fri': ('Vin', 'Пт'),
    'Sat': ('Sâm', 'Сб'),
    'Sun': ('Dum', 'Вс'),
  };

  /// "22 October, 2023" / "Sun 4" -> traducere; în EN rămâne neschimbat.
  String date(String text) {
    if (language == AppLanguage.en) return text;
    final ro = language == AppLanguage.ro;
    var out = text.replaceAll(',', '');
    for (final e in {..._months, ..._weekdays}.entries) {
      out = out.replaceAll(
          RegExp('\\b${e.key}\\b'), ro ? e.value.$1 : e.value.$2);
    }
    return out;
  }

  /// "10.30 AM" -> "10:30" (format 24h) în RO/RU; în EN rămâne neschimbat.
  String time(String text) {
    if (language == AppLanguage.en) return text;
    return text.replaceAllMapped(
      RegExp(r'(\d{1,2})[.:](\d{2})\s*(AM|PM)', caseSensitive: false),
      (m) {
        var h = int.parse(m.group(1)!) % 12;
        if (m.group(3)!.toUpperCase() == 'PM') h += 12;
        return '${h.toString().padLeft(2, '0')}:${m.group(2)}';
      },
    );
  }
}
