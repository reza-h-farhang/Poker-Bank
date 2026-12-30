import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:poker_bank/app/poker_bank_app.dart';
import 'package:poker_bank/app/providers.dart';
import 'package:poker_bank/core/database/app_database.dart';
import 'package:poker_bank/core/database/database_holder.dart';
import 'package:poker_bank/shared/app_widgets.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'helpers/test_database.dart';

void main() {
  late Directory directory;
  late AppDatabase database;

  setUp(() async {
    directory = await createTempDbDir();
    database = await openTestDatabase(
      directory: directory,
      factory: databaseFactoryFfiNoIsolate,
    );
  });

  tearDown(() async {
    await database.close();
    if (directory.existsSync()) {
      directory.deleteSync(recursive: true);
    }
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseHolderProvider.overrideWithValue(DatabaseHolder(database)),
        ],
        child: const PokerBankApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows home and can switch to Persian RTL', (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('en');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    await pumpApp(tester);

    expect(find.text('Poker Bank'), findsWidgets);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Persian'));
    await tester.pumpAndSettle();

    expect(find.text('تنظیمات'), findsWidgets);
    final direction = tester.widget<Directionality>(
      find.byType(Directionality).first,
    );
    expect(direction.textDirection, TextDirection.rtl);
  });

  testWidgets('switches between light and dark themes', (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('en');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    await pumpApp(tester);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Settings').first)).brightness,
      Brightness.dark,
    );

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Settings').first)).brightness,
      Brightness.light,
    );
  });

  testWidgets('adds a player profile from the players tab', (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('en');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    await pumpApp(tester);

    await tester.tap(find.text('Players'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Nima');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Nima'), findsOneWidget);
  });

  testWidgets('opens the designed session flow from the dashboard', (
    tester,
  ) async {
    tester.platformDispatcher.localeTestValue = const Locale('en');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    await pumpApp(tester);

    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('Manage your poker sessions easily'), findsOneWidget);

    await tester.tap(find.text('Players'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Nima');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New session'));
    await tester.pumpAndSettle();

    expect(find.text('Game Structure'), findsOneWidget);
    expect(find.text('Expense Boxes'), findsOneWidget);
    await tester.tap(find.byType(AddAvatarButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nima').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.save_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Start session'), findsOneWidget);
    await tester.tap(find.text('Start session'));
    await tester.pumpAndSettle();

    expect(find.text('Players'), findsWidgets);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('Top-Up'), findsOneWidget);
    expect(find.text('Cash-out'), findsOneWidget);

    await tester.tap(find.text('Expenses'));
    await tester.pumpAndSettle();
    expect(find.text('Total Target'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish game'));
    await tester.pumpAndSettle();

    expect(find.text('Settlement'), findsOneWidget);
    expect(find.text('Player Cash-Outs'), findsOneWidget);
    expect(find.text('Finalize Settlement'), findsOneWidget);
  });
}
