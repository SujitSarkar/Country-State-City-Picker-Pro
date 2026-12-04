import 'package:country_state_city_pro/country_state_city_pro.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  late CountryStateCityRepository repo;
  setUp(() => repo = testRepository());

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Locale? locale,
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('fr'), Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  CountryStateCityController controller() {
    final c = CountryStateCityController(repository: repo);
    addTearDown(c.dispose);
    return c;
  }

  Future<void> open(WidgetTester tester, String field) async {
    await tester.tap(find.widgetWithText(TextFormField, field));
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField).last, text);
    await tester.pumpAndSettle();
  }

  testWidgets('top-level states list regions with all their cities', (
    tester,
  ) async {
    final c = controller();
    await pump(
      tester,
      CountryStateCityPicker(
        controller: c,
        initialCountry: 'IT',
        stateLevel: CscStateLevel.topLevel,
      ),
    );
    await open(tester, 'State');
    await search(tester, 'lombardy');
    await tester.tap(find.text('Lombardy').last);
    await tester.pumpAndSettle();
    expect(c.state?.name, 'Lombardy');
    await open(tester, 'City');
    await search(tester, 'milan');
    expect(find.text('Milan'), findsWidgets);
  });

  testWidgets('states can be grouped under their region', (tester) async {
    await pump(
      tester,
      CountryStateCityPicker(
        controller: controller(),
        initialCountry: 'IT',
        groupStatesByRegion: true,
      ),
    );
    await open(tester, 'State');
    final header = find.text('Abruzzo');
    expect(header, findsOneWidget);
    expect(tester.getSemantics(header), isSemantics(isHeader: true));
    // While searching, each match shows its region underneath.
    await search(tester, 'bergamo');
    expect(find.text('Lombardy'), findsOneWidget);
  });

  testWidgets('a state can be typed for a territory without states', (
    tester,
  ) async {
    final c = controller();
    await pump(
      tester,
      CountryStateCityPicker(controller: c, initialCountry: 'GI'),
    );
    await open(tester, 'State');
    expect(find.text('Type to add your own'), findsOneWidget);
    await search(tester, 'Westside');
    await tester.tap(find.text('Use "Westside"'));
    await tester.pumpAndSettle();
    expect(c.state?.isCustom, isTrue);
    expect(find.widgetWithText(TextFormField, 'Westside'), findsOneWidget);
  });

  testWidgets('countries with states do not offer a typed state', (
    tester,
  ) async {
    await pump(
      tester,
      CountryStateCityPicker(controller: controller(), initialCountry: 'BD'),
    );
    await open(tester, 'State');
    await search(tester, 'ch');
    expect(find.textContaining('Use "'), findsNothing);
    expect(find.text('Chandpur'), findsOneWidget);
  });

  testWidgets('clear buttons empty a field and the ones after it', (
    tester,
  ) async {
    final c = controller();
    await pump(
      tester,
      CountryStateCityPicker(
        controller: c,
        initialCountry: 'US',
        initialState: 'California',
        initialCity: 'San Francisco',
        showClearButton: true,
      ),
    );
    expect(find.byTooltip('Clear'), findsNWidgets(3));
    await tester.tap(find.byTooltip('Clear').at(1)); // state
    await tester.pumpAndSettle();
    expect(c.country?.iso2, 'US');
    expect(c.state, isNull);
    expect(c.city, isNull);
    expect(find.byTooltip('Clear'), findsOneWidget);
  });

  testWidgets('arrow keys and Enter pick from the list', (tester) async {
    final c = controller();
    await pump(
      tester,
      CountryStateCityPicker(
        controller: c,
        style: const CscPickerStyle(autofocusSearch: true),
      ),
    );
    await open(tester, 'Country');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(c.country?.name, 'Aland Islands'); // the second entry

    // Typing highlights the first match, so Enter picks it.
    await open(tester, 'Country');
    await tester.enterText(find.byType(TextField).last, 'bangla');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(c.country?.iso2, 'BD');
  });

  testWidgets('a far-away highlighted row scrolls into view', (tester) async {
    await pump(
      tester,
      CountryStateCityPicker(
        controller: controller(),
        style: const CscPickerStyle(autofocusSearch: true),
      ),
    );
    await open(tester, 'Country');
    for (var i = 0; i < 6; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pumpAndSettle();
    }
    // 60 entries down is far below the first screen.
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).last)
        .position;
    expect(position.pixels, greaterThan(1000));
  });

  testWidgets('labels and country names follow the app locale', (tester) async {
    await pump(
      tester,
      CountryStateCityPicker(controller: controller()),
      locale: const Locale('fr'),
    );
    expect(find.text('Pays'), findsOneWidget);
    expect(find.text('Région'), findsOneWidget);
    await open(tester, 'Pays');
    await search(tester, 'allemagne');
    expect(find.text('Allemagne'), findsOneWidget);
    await tester.tap(find.text('Allemagne'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'Allemagne'), findsOneWidget);
  });

  testWidgets('right-to-left: Arabic labels, title on the right', (
    tester,
  ) async {
    await pump(
      tester,
      CountryStateCityPicker(controller: controller()),
      locale: const Locale('ar'),
    );
    expect(find.text('الدولة'), findsOneWidget);
    await open(tester, 'الدولة');
    final sheet = tester.getRect(find.byType(CscSelectionSheet<CountryModel>));
    final title = tester.getRect(find.text('الدولة').last);
    expect(sheet.right - title.right, lessThan(30));
    expect(tester.takeException(), isNull);
  });

  testWidgets('200 % text scale lays out without overflow', (tester) async {
    await pump(
      tester,
      CountryStateCityPicker(
        controller: controller(),
        initialCountry: 'BD',
        showPhoneCode: true,
        showClearButton: true,
      ),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    await open(tester, 'Country');
    expect(tester.takeException(), isNull);
    expect(find.text('Bangladesh'), findsWidgets);
  });

  testWidgets('list rows expose button and selected semantics', (tester) async {
    await pump(
      tester,
      CountryStateCityPicker(controller: controller(), initialCountry: 'BD'),
    );
    await open(tester, 'Country');
    await search(tester, 'bangladesh');
    expect(
      tester.getSemantics(find.text('Bangladesh').last),
      isSemantics(isButton: true, isSelected: true),
    );
  });

  group('CscPhoneField', () {
    testWidgets('reports E.164 numbers and detects pasted codes', (
      tester,
    ) async {
      CscPhoneNumber? number;
      await pump(
        tester,
        CscPhoneField(
          initialCountry: 'BD',
          repository: repo,
          onChanged: (n) => number = n,
        ),
      );
      expect(find.text('+880'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '01712-345678');
      await tester.pump();
      expect(number?.e164, '+8801712345678');
      expect(number?.isValidLength, isTrue);

      await tester.enterText(find.byType(TextField), '+44 7911 123456');
      await tester.pump();
      expect(number?.country?.iso2, 'GB');
      expect(number?.nationalNumber, '7911123456');
      expect(find.text('+44'), findsOneWidget);
    });

    testWidgets('validates the length and changes country', (tester) async {
      final form = GlobalKey<FormState>();
      await pump(
        tester,
        Form(
          key: form,
          child: CscPhoneField(initialCountry: 'US', repository: repo),
        ),
      );
      await tester.enterText(find.byType(TextField), '12');
      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Enter a valid phone number'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel(RegExp('Country code')));
      await tester.pumpAndSettle();
      await search(tester, 'india');
      await tester.tap(find.text('India'));
      await tester.pumpAndSettle();
      expect(find.text('+91'), findsOneWidget);
    });

    testWidgets('follows initialCountry until a number is typed', (
      tester,
    ) async {
      Widget field(String? code) =>
          CscPhoneField(initialCountry: code, repository: repo);
      await pump(tester, field(null));
      expect(find.byIcon(Icons.language_rounded), findsOneWidget);

      await pump(tester, field('BD'));
      await tester.pumpAndSettle();
      expect(find.text('+880'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '1712');
      await pump(tester, field('IN'));
      await tester.pumpAndSettle();
      expect(find.text('+880'), findsOneWidget);
    });

    test('CscPhoneNumber keeps Italian leading zeros', () {
      const it = CountryModel(
        id: 1,
        name: 'Italy',
        iso2: 'IT',
        phoneCode: '39',
      );
      const gb = CountryModel(id: 2, name: 'UK', iso2: 'GB', phoneCode: '44');
      expect(
        const CscPhoneNumber(country: it, nationalNumber: '0612345678').e164,
        '+390612345678',
      );
      expect(
        const CscPhoneNumber(country: gb, nationalNumber: '07911123456').e164,
        '+447911123456',
      );
      expect(
        const CscPhoneNumber(country: null, nationalNumber: '123').e164,
        '',
      );
    });
  });

  Future<T?> openStandalone<T>(
    WidgetTester tester,
    Future<T?> Function(BuildContext) show,
  ) async {
    T? result;
    await pump(
      tester,
      Builder(
        builder: (context) => ElevatedButton(
          onPressed: () async => result = await show(context),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return Future.value(result);
  }

  testWidgets('showCurrencyPicker finds a currency by country', (tester) async {
    CurrencyModel? result;
    await openStandalone<void>(
      tester,
      (context) async =>
          result = await showCurrencyPicker(context, repository: repo),
    );
    expect(find.text('Currency'), findsOneWidget);
    await search(tester, 'japan');
    await tester.tap(find.text('Japanese yen'));
    await tester.pumpAndSettle();
    expect(result?.code, 'JPY');
  });

  testWidgets('showTimezonePicker finds a zone by city', (tester) async {
    CountryTimezone? result;
    await openStandalone<void>(
      tester,
      (context) async =>
          result = await showTimezonePicker(context, repository: repo),
    );
    await search(tester, 'dhaka');
    await tester.tap(find.text('Dhaka'));
    await tester.pumpAndSettle();
    expect(result?.zoneName, 'Asia/Dhaka');
  });

  group('controller', () {
    test('selectNearestCity fills country, state and city', () async {
      final c = CountryStateCityController(repository: testRepository());
      addTearDown(c.dispose);
      final city = await c.selectNearestCity(45.4642, 9.19); // Milan
      expect(city, isNotNull);
      expect(c.country?.iso2, 'IT');
      expect(c.state?.name, 'Milan');
      expect(c.city, city);

      c.stateLevel = CscStateLevel.topLevel;
      await c.selectNearestCity(45.4642, 9.19);
      expect(c.state?.name, 'Lombardy');
      expect(c.cities, contains(city));
    });

    test('selectByName keeps a typed-in state when allowed', () async {
      final c = CountryStateCityController(repository: testRepository());
      addTearDown(c.dispose);
      expect(await c.selectByName(country: 'GI', state: 'Westside'), isFalse);
      expect(
        await c.selectByName(
          country: 'GI',
          state: 'Westside',
          city: 'Harbour',
          allowCustomState: true,
        ),
        isTrue,
      );
      expect(c.state?.isCustom, isTrue);
      expect(c.city?.isCustom, isTrue);
    });
  });

  group('CscLabels presets', () {
    test('every supported language is translated and complete', () {
      for (final code in CscLabels.supportedLanguages) {
        final labels = CscLabels.forLocale(Locale(code));
        expect(labels.useCustom, contains('{value}'), reason: code);
        if (code != 'en') {
          expect(labels, isNot(const CscLabels()), reason: code);
          expect(labels.countryLabel, isNot('Country'), reason: code);
        }
      }
      expect(CscLabels.forLocale(const Locale('xx')), const CscLabels());
      expect(
        CscLabels.forLocale(const Locale('pt', 'BR')).countryLabel,
        'País',
      );
    });

    test('copyWith keeps the preset', () {
      final labels = CscLabels.forLocale(const Locale('de'))
          .copyWith(stateLabel: 'Bundesland');
      expect(labels.stateLabel, 'Bundesland');
      expect(labels.countryLabel, 'Land');
    });
  });
}
