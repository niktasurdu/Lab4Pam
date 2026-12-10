import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab4pam/core/error/failures.dart';
import 'package:lab4pam/injection.dart';
import 'package:lab4pam/main.dart';

import 'fakes.dart';

void main() {
  testWidgets('Home shows API data, search filters, details open',
      (tester) async {
    final deps = AppDependencies.withRepository(FakeHealthRepository());
    await tester.pumpWidget(HealthApp(dependencies: deps));
    await tester.pump();

    expect(find.text('Hi, Jonathan'), findsOneWidget);
    expect(find.text('Nearby Doctors (2)'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Sonja');
    await tester.pump();
    expect(find.text('Nearby Doctors (1)'), findsOneWidget);

    await tester.tap(find.text('Dr. Sonja Litel'));
    await tester.pumpAndSettle();
    expect(find.text('Book an Appointment'), findsOneWidget);
    expect(find.text('\$120.00'), findsOneWidget);
    expect(find.text('Dental Specialist • Denteeth'), findsOneWidget);
  });

  testWidgets('language switch translates the page to RO and RU',
      (tester) async {
    final deps = AppDependencies.withRepository(FakeHealthRepository());
    await tester.pumpWidget(HealthApp(dependencies: deps));
    await tester.pump();

    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Română').last);
    await tester.pumpAndSettle();

    expect(find.text('Bună, Jonathan'), findsOneWidget);
    expect(find.text('Medici în apropiere (2)'), findsOneWidget);
    expect(find.text('Servicii medicale'), findsOneWidget);
    expect(find.text('Medic de familie'), findsOneWidget);
    expect(find.text('Acasă'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Русский').last);
    await tester.pumpAndSettle();

    expect(find.text('Привет, Jonathan'), findsOneWidget);
    expect(find.text('Врачи рядом (2)'), findsOneWidget);
    expect(find.text('Избранное'), findsOneWidget);
  });

  testWidgets('Error state shows message and Retry', (tester) async {
    final repo = FakeHealthRepository(feedFailure: const NetworkFailure());
    await tester.pumpWidget(
        HealthApp(dependencies: AppDependencies.withRepository(repo)));
    await tester.pump();

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text(const NetworkFailure().message), findsOneWidget);

    repo.feedFailure = null;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.text('Hi, Jonathan'), findsOneWidget);
    expect(repo.feedCalls, 2);
  });
}
