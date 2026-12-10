import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab4pam/core/error/failures.dart';
import 'package:lab4pam/core/network/api_client.dart';
import 'package:lab4pam/core/result.dart';
import 'package:lab4pam/data/datasources/health_local_data_source.dart';
import 'package:lab4pam/data/datasources/health_remote_data_source.dart';
import 'package:lab4pam/data/repositories/health_repository_impl.dart';

import '../helpers.dart';

/// Construiește tot stratul Data peste un client HTTP fals.
HealthRepositoryImpl repoWith(
  MockClientHandler handler, {
  Duration timeout = const Duration(seconds: 5),
  TextLoader? local,
}) {
  final client = ApiClient(
    httpClient: MockClient(handler),
    baseUrl: 'https://api.test/v2',
    timeout: timeout,
  );
  return HealthRepositoryImpl(
    HealthRemoteDataSourceImpl(client),
    HealthLocalDataSourceImpl(local ?? (_) async => fixture('doctors_local.json')),
  );
}

Failure failureOf(Result<Object?> r) =>
    r.when(ok: (_) => throw StateError('expected Err'), err: (f) => f);

void main() {
  test('GET /feed returns HomeFeed on 200', () async {
    late Uri requested;
    final repo = repoWith((req) async {
      requested = req.url;
      return http.Response(fixture('feed.json'), 200,
          headers: {'content-type': 'application/json'});
    });

    final result = await repo.getHomeFeed();

    expect(requested.toString(), 'https://api.test/v2/feed');
    final feed = result.when(ok: (d) => d, err: (f) => fail(f.message));
    // 2 medici de la API (primii) + 10 din sursa locală.
    expect(feed.doctors, hasLength(12));
    expect(feed.doctors.first.name, 'Dr. Emmly Lestiryno');
    // Medicii de la API primesc rating / preț din datele locale.
    expect(feed.doctors.first.rating, 4.8);
    expect(feed.doctors.first.price, 60);
    expect(feed.doctors.last.id, 'doctor-110');
  });

  test('local data failure -> still shows API doctors', () async {
    final repo = repoWith(
      (_) async => http.Response(fixture('feed.json'), 200),
      local: (_) async => throw Exception('missing asset'),
    );
    final feed = (await repo.getHomeFeed())
        .when(ok: (d) => d, err: (f) => fail(f.message));
    expect(feed.doctors, hasLength(2));
    expect(feed.doctors.first.rating, isNull);
  });

  test('API failure -> Err even if local data exists', () async {
    final repo = repoWith((_) async => http.Response('down', 503));
    expect(failureOf(await repo.getHomeFeed()), isA<ServerFailure>());
  });

  test('GET /feed/details sends the doctor id as query parameter', () async {
    late Uri requested;
    final repo = repoWith((req) async {
      requested = req.url;
      return http.Response(fixture('details.json'), 200);
    });

    final result = await repo.getAppointmentDetails('doctor-002');

    expect(requested.path, '/v2/feed/details');
    expect(requested.queryParameters['id'], 'doctor-002');
    expect(result, isA<Ok>());
  });

  test('HTTP 500 -> ServerFailure', () async {
    final repo = repoWith((_) async => http.Response('oops', 500));
    final f = failureOf(await repo.getHomeFeed());
    expect(f, isA<ServerFailure>());
    expect((f as ServerFailure).statusCode, 500);
  });

  test('network error -> NetworkFailure', () async {
    final repo = repoWith((_) async => throw http.ClientException('no route'));
    expect(failureOf(await repo.getHomeFeed()), isA<NetworkFailure>());
  });

  test('slow server -> TimeoutFailure', () async {
    final repo = repoWith(
      (_) => Completer<http.Response>().future, // nu răspunde niciodată
      timeout: const Duration(milliseconds: 50),
    );
    expect(failureOf(await repo.getHomeFeed()), isA<TimeoutFailure>());
  });

  test('invalid JSON -> ParsingFailure', () async {
    final repo = repoWith((_) async => http.Response('<html>', 200));
    expect(failureOf(await repo.getHomeFeed()), isA<ParsingFailure>());
  });

  test('wrong JSON shape -> ParsingFailure', () async {
    final repo =
        repoWith((_) async => http.Response('{"user": "not an object"}', 200));
    expect(failureOf(await repo.getHomeFeed()), isA<ParsingFailure>());
  });
}
