import 'package:flutter_app/app.dart';
import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_auth_service.dart';

void main() {
  setUpAll(() async {
    await AppStrings.load();
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    FakeAuthService? auth,
  }) async {
    await tester.pumpWidget(
      PointAndClickApp(authService: auth ?? FakeAuthService()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('Map lists the starting location', (WidgetTester tester) async {
    await pumpApp(tester);

    expect(find.text('Карта'), findsOneWidget);
    expect(find.text('Таверна'), findsOneWidget);
    expect(find.text('Площадь'), findsNothing);
  });

  testWidgets('Opening a location plays entry dialogue then hotspots',
      (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Таверна'));
    await tester.pumpAndSettle();

    expect(find.text('Таверна'), findsWidgets);
    expect(
      find.text('Вы входите в тёплую таверну. За стойкой кто-то протирает кружки.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Оглядеться'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Просто осмотреться'));
    await tester.pumpAndSettle();

    expect(find.text('Хозяйка'), findsOneWidget);
    expect(find.text('Доска объявлений'), findsOneWidget);
  });

  testWidgets('Innkeeper dialogue unlocks the square on the map',
      (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Таверна'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Оглядеться'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Просто осмотреться'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Хозяйка'));
    await tester.pumpAndSettle();
    expect(
      find.text('Добро пожаловать. Комната, еда — или просто переждать дождь?'),
      findsOneWidget,
    );

    await tester.tap(find.text('Пока ничего.'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Карта'));
    await tester.pumpAndSettle();

    expect(find.text('Площадь'), findsOneWidget);
  });

  testWidgets('Returning auth skips the inn intro', (WidgetTester tester) async {
    await pumpApp(tester, auth: FakeAuthService(existingUid: 'returning'));

    await tester.tap(find.text('Таверна'));
    await tester.pumpAndSettle();

    expect(
      find.text('Вы входите в тёплую таверну. За стойкой кто-то протирает кружки.'),
      findsNothing,
    );
    expect(find.text('Хозяйка'), findsOneWidget);
  });
}
