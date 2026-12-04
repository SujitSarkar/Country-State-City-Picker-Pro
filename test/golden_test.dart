@Tags(['golden'])
library;

import 'dart:io';

import 'package:country_state_city_pro/country_state_city_pro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Pixel snapshots of the list in each mode and theme, and right-to-left.
///
/// Font rendering differs between operating systems, so the images are
/// made and checked on macOS only (CI runs them on a macOS runner).
/// Regenerate after an intended visual change with:
///
///     flutter test --update-goldens --tags golden
void main() {
  final skip = Platform.isMacOS ? null : 'Goldens are rendered on macOS';

  Future<void> snapshot(
    WidgetTester tester,
    String name, {
    CscPickerMode mode = CscPickerMode.bottomSheet,
    Brightness brightness = Brightness.light,
    Locale? locale,
    String field = 'Country',
    String? initialCountry,
    bool groupStatesByRegion = false,
  }) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = CountryStateCityController(repository: testRepository());
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          brightness: brightness,
        ),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: CountryStateCityPicker(
              controller: controller,
              mode: mode,
              initialCountry: initialCountry,
              groupStatesByRegion: groupStatesByRegion,
              showClearButton: true,
              favoriteCountries: const ['BD', 'IN', 'US'],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextFormField, field));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  testWidgets('bottom sheet, light', skip: skip != null, (tester) async {
    await snapshot(tester, 'bottom_sheet_light');
  });

  testWidgets('bottom sheet, dark', skip: skip != null, (tester) async {
    await snapshot(tester, 'bottom_sheet_dark', brightness: Brightness.dark);
  });

  testWidgets('top dialog', skip: skip != null, (tester) async {
    await snapshot(tester, 'dialog_light', mode: CscPickerMode.dialog);
  });

  testWidgets('center dialog, dark', skip: skip != null, (tester) async {
    await snapshot(
      tester,
      'center_dialog_dark',
      mode: CscPickerMode.centerDialog,
      brightness: Brightness.dark,
    );
  });

  testWidgets('right to left', skip: skip != null, (tester) async {
    await snapshot(
      tester,
      'bottom_sheet_rtl',
      locale: const Locale('ar'),
      field: 'الدولة',
    );
  });

  testWidgets('states grouped by region', skip: skip != null, (tester) async {
    await snapshot(
      tester,
      'grouped_states',
      field: 'State',
      initialCountry: 'IT',
      groupStatesByRegion: true,
    );
  });
}
