# Lab 4 – Health App (REST API + Clean Architecture)

Același design ca în Lab 3, dar datele vin de la serviciul Web (varianta 2):

| Endpoint | Folosit pentru |
|---|---|
| `GET https://test-api-jlbn.onrender.com/lab2026/v2/feed` | ecranul Home (user, programare, servicii, medici) |
| `GET https://test-api-jlbn.onrender.com/lab2026/v2/feed/details?id=<doctorId>` | ecranul de detalii / programare |

Pe lângă API mai există o **sursă de date locală**, `assets/data/doctors_local.json`, citită de `HealthLocalDataSource`. Ea conține:
- 10 medici suplimentari, afișați după cei 2 de la API;
- rating, recenzii, ani de experiență și preț pentru toți medicii (API-ul nu le trimite).

`HealthRepositoryImpl` combină cele două surse. API-ul rămâne sursa principală: dacă el nu răspunde, apare eroarea. Dacă lipsește fișierul local, se afișează doar medicii de la API.

**Sortare (10 criterii):** implicit, nume A-Z / Z-A, cei mai apropiați / cei mai îndepărtați, rating, număr de recenzii, experiență, preț crescător / descrescător.

**Limbi:** engleză, română și rusă, cu butonul de limbă din Home. Implicit se folosește limba telefonului. Textele sunt în `presentation/l10n/app_strings.dart`. Ce vine de la API în engleză (salut, titluri, specialități, servicii, date) se traduce în RO/RU; în engleză se afișează exact cum vine. Orele devin format 24h în RO/RU.

## Straturi (Clean Architecture)

```
lib/
├── core/                 comun tuturor straturilor
│   ├── error/            exceptions.dart (Data), failures.dart (Domain)
│   ├── network/          api_config.dart (URL-uri), api_client.dart (http + JSON)
│   ├── theme/            culori și temă
│   └── result.dart       Result<T> = Ok(data) | Err(failure)
├── domain/               logica aplicației, Dart pur (fără Flutter, fără HTTP)
│   ├── entities/         Doctor, HomeFeed, AppointmentDetails, ...
│   ├── repositories/     HealthRepository (doar interfața)
│   └── usecases/         GetHomeFeed, GetAppointmentDetails, BookAppointment, FilterDoctors
├── data/                 accesul la date
│   ├── models/           DTO-uri cu fromJson / toJson / toEntity
│   ├── datasources/      HealthRemoteDataSource (apelează API-ul)
│   └── repositories/     HealthRepositoryImpl (DTO -> Entity, Exception -> Failure)
├── presentation/         UI
│   ├── cubits/           HomeCubit, DetailsCubit (+ stări)
│   ├── screens/          Home, Favorites, Details, MainShell
│   └── widgets/          componente reutilizabile
├── injection.dart        leagă straturile (dependency injection)
└── main.dart
```

Regula dependențelor: **Presentation → Domain ← Data**. Domain nu importă nimic din Data sau Presentation.

## Fluxul datelor (UI → API → UI)

1. `main.dart` creează `HomeCubit` și apelează `load()`.
2. `HomeCubit` emite **Loading** și apelează use case-ul `GetHomeFeed`.
3. `GetHomeFeed` apelează `HealthRepository.getHomeFeed()` (interfață din Domain).
4. Implementarea `HealthRepositoryImpl` apelează `HealthRemoteDataSource.fetchFeed()`.
5. Data source-ul folosește `ApiClient.getJson('/feed')` → **HTTP GET**.
6. `ApiClient` verifică status-ul și face `jsonDecode` → `Map<String, dynamic>`.
7. **Deserializare**: `FeedResponseModel.fromJson(json)` → DTO-uri.
8. Repository-ul transformă DTO → entități (`toEntity()`) și întoarce `Ok(HomeFeed)`.
   La eroare: excepția devine `Err(NetworkFailure / TimeoutFailure / ServerFailure / ParsingFailure)`.
9. `HomeCubit` primește `Result`: emite **Success** / **Empty** / **Error**.
10. `HomeScreen` (BlocBuilder) redesenează UI-ul pentru noua stare.

La apăsarea pe un medic, `DetailsCubit` face același drum prin `GetAppointmentDetails` → `GET /feed/details`.

## Stări gestionate
- **Loading**: prima încărcare (serverul Render poate dormi ~1 min la primul request).
- **Success**: lista de medici, căutare, filtrare pe serviciu, sortare, favorite.
- **Empty**: API-ul nu întoarce medici sau filtrele nu au rezultate.
- **Error**: mesaj specific + buton Retry. La pull-to-refresh eșuat, datele rămân și apare un SnackBar.

## Observații despre API
- Are doar endpoint-uri GET; `POST` întoarce 404. De aceea `bookAppointment` e confirmat local în `HealthRepositoryImpl`. Doar acea metodă s-ar schimba dacă ar exista un endpoint.
- `/feed/details` întoarce aceleași detalii pentru orice medic. Numele și poza vin din lista de medici, restul (clinică, preț, ore, zile) din API.
- Serverul nu trimite header-e CORS, deci versiunea **web** e blocată de browser. Pe Android și Windows funcționează.

## Rulare
```
flutter pub get
flutter run                  # pe emulator / telefon
flutter test                 # 36 teste (modele, repository cu MockClient, use case, cubit, traduceri, UI)
dart run tool/check_api.dart # verifică API-ul real, fără UI
```
