import 'package:country_state_city_pro/country_state_city_pro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  // A fresh repository per test: futures cached by another test's fake-async
  // zone would never complete in this one.
  late CountryStateCityRepository repo;

  setUp(() => repo = testRepository());

  Future<void> pumpPicker(
    WidgetTester tester,
    Widget Function(CountryStateCityController controller) build, {
    CountryStateCityController? controller,
  }) async {
    final c = controller ?? CountryStateCityController(repository: repo);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: build(c),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> choose(
    WidgetTester tester,
    String field,
    String search,
    String item,
  ) async {
    await tester.tap(find.widgetWithText(TextFormField, field));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, search);
    await tester.pumpAndSettle();
    await tester.tap(find.text(item).last);
    await tester.pumpAndSettle();
  }

  testWidgets('legacy constructor fills the text controllers', (tester) async {
    final country = TextEditingController();
    final state = TextEditingController();
    final city = TextEditingController();
    CountryModel? pickedCountry;
    CityModel? pickedCity;

    await pumpPicker(
      tester,
      (c) => CountryStateCityPicker(
        controller: c,
        country: country,
        state: state,
        city: city,
        dialogColor: Colors.grey.shade200,
        textFieldDecoration: const InputDecoration(filled: true),
        onCountryChanged: (v) => pickedCountry = v,
        onCityChanged: (v) => pickedCity = v,
      ),
    );

    expect(find.text('Country'), findsOneWidget);
    await choose(tester, 'Country', 'bangla', 'Bangladesh');
    expect(country.text, 'Bangladesh');
    expect(pickedCountry?.iso2, 'BD');

    await choose(tester, 'State', 'chatto', 'Chattogram');
    expect(state.text, 'Chattogram');

    await tester.tap(find.widgetWithText(TextFormField, 'City'));
    await tester.pumpAndSettle();
    final firstCity = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(ListView),
            matching: find.byType(Text),
          ),
        )
        .first
        .data!;
    await tester.tap(find.text(firstCity).last);
    await tester.pumpAndSettle();
    expect(city.text, firstCity);
    expect(pickedCity?.name, firstCity);
    expect(pickedCity?.countryCode, 'BD');
  });

  testWidgets('changing the country clears state and city', (tester) async {
    final controller = CountryStateCityController(repository: repo);
    await controller.selectByName(country: 'BD', state: 'Dhaka');
    await pumpPicker(
      tester,
      (c) => CountryStateCityPicker(controller: c),
      controller: controller,
    );
    expect(find.text('Dhaka'), findsOneWidget);
    await choose(tester, 'Country', 'turk', 'Turkey');
    expect(controller.state, isNull);
    expect(find.text('Dhaka'), findsNothing);
  });

  testWidgets('initialCountry with hidden country field (fixed country)', (
    tester,
  ) async {
    StateModel? picked;
    await pumpPicker(
      tester,
      (c) => CountryStateCityPicker(
        controller: c,
        initialCountry: 'IN',
        showCountry: false,
        onStateChanged: (s) => picked = s,
      ),
    );
    expect(find.widgetWithText(TextFormField, 'Country'), findsNothing);
    await choose(tester, 'State', 'kerala', 'Kerala');
    expect(picked?.countryCode, 'IN');
  });

  testWidgets('prefills from existing controller text (edit forms)', (
    tester,
  ) async {
    final controller = CountryStateCityController(repository: repo);
    await pumpPicker(
      tester,
      (c) => CountryStateCityPicker(
        controller: c,
        country: TextEditingController(text: 'United States'),
        state: TextEditingController(text: 'California'),
        city: TextEditingController(text: 'San Francisco'),
      ),
      controller: controller,
    );
    expect(controller.country?.iso2, 'US');
    expect(controller.state?.name, 'California');
    expect(controller.city?.name, 'San Francisco');
  });

  testWidgets('issue #1/#4: field and list text styles are customizable', (
    tester,
  ) async {
    const fieldStyle = TextStyle(color: Colors.red, fontSize: 21);
    const itemStyle = TextStyle(color: Colors.green, fontSize: 19);
    await pumpPicker(
      tester,
      (c) => CountryStateCityPicker(
        controller: c,
        initialCountry: 'BD',
        textStyle: fieldStyle,
        style: const CscPickerStyle(
          itemTextStyle: itemStyle,
          backgroundColor: Colors.black,
        ),
      ),
    );
    final editable = tester.widget<EditableText>(
      find.byType(EditableText).first,
    );
    expect(editable.style.color, Colors.red);
    expect(editable.style.fontSize, 21);

    await tester.tap(find.widgetWithText(TextFormField, 'State'));
    await tester.pumpAndSettle();
    final item = tester.widget<Text>(find.text('Barishal').last);
    expect(item.style?.color, Colors.green);
    expect(item.style?.fontSize, 19);
  });

  testWidgets('custom labels translate every text', (tester) async {
    await pumpPicker(
      tester,
      (c) => CountryStateCityPicker(
        controller: c,
        labels: const CscLabels(
          countryLabel: 'Pays',
          stateLabel: 'Région',
          cityLabel: 'Ville',
          searchHint: 'Rechercher',
          close: 'Fermer',
        ),
        countryNameLocale: 'fr',
        // The bottom sheet has no close button; the dialog does.
        mode: CscPickerMode.dialog,
      ),
    );
    expect(find.text('Pays'), findsOneWidget);
    expect(find.text('Région'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextFormField, 'Pays'));
    await tester.pumpAndSettle();
    expect(find.text('Rechercher'), findsOneWidget);
    expect(find.text('Fermer'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'allemagne');
    await tester.pumpAndSettle();
    expect(find.text('Allemagne'), findsOneWidget);
  });

  testWidgets('typed city can be used when not in the list', (tester) async {
    final city = TextEditingController();
    CityModel? picked;
    await pumpPicker(
      tester,
      (c) => CountryStateCityPicker(
        controller: c,
        initialCountry: 'BD',
        initialState: 'Dhaka',
        city: city,
        onCityChanged: (v) => picked = v,
      ),
    );
    await tester.tap(find.widgetWithText(TextFormField, 'City'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'My Village');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use "My Village"'));
    await tester.pumpAndSettle();
    expect(city.text, 'My Village');
    expect(picked?.isCustom, isTrue);
  });

  testWidgets('allowCustomCity: false hides the typed entry', (tester) async {
    await pumpPicker(
      tester,
      (c) => CountryStateCityPicker(
        controller: c,
        initialCountry: 'BD',
        initialState: 'Dhaka',
        allowCustomCity: false,
      ),
    );
    await tester.tap(find.widgetWithText(TextFormField, 'City'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'zzzz');
    await tester.pumpAndSettle();
    expect(find.textContaining('Use "'), findsNothing);
    expect(find.text('No results found'), findsOneWidget);
  });

  testWidgets('countryFilter and favoriteCountries', (tester) async {
    await pumpPicker(
      tester,
      (c) => CountryStateCityPicker(
        controller: c,
        countryFilter: const ['US', 'CA', 'MX'],
        favoriteCountries: const ['MX'],
        showPhoneCode: true,
      ),
    );
    await tester.tap(find.widgetWithText(TextFormField, 'Country'));
    await tester.pumpAndSettle();
    expect(find.text('Germany'), findsNothing);
    expect(find.text('Canada'), findsOneWidget);
    expect(find.text('Mexico'), findsNWidgets(2)); // pinned + in list
    expect(find.text('+52'), findsWidgets);
  });

  testWidgets('tapping state without a country shows a message', (
    tester,
  ) async {
    await pumpPicker(tester, (c) => CountryStateCityPicker(controller: c));
    await tester.tap(find.widgetWithText(TextFormField, 'State'));
    await tester.pump();
    expect(find.text('Select a country first'), findsOneWidget);
  });

  testWidgets('validators work inside a Form', (tester) async {
    final formKey = GlobalKey<FormState>();
    await pumpPicker(
      tester,
      (c) => Form(
        key: formKey,
        child: CountryStateCityPicker(
          controller: c,
          countryValidator: (v) =>
              (v == null || v.isEmpty) ? 'Country required' : null,
        ),
      ),
    );
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Country required'), findsOneWidget);
  });

  testWidgets('explicit bottom sheet mode and horizontal layout', (
    tester,
  ) async {
    await pumpPicker(
      tester,
      (c) => CountryStateCityPicker(
        controller: c,
        mode: CscPickerMode.bottomSheet,
        direction: Axis.horizontal,
        showCity: false,
      ),
    );
    expect(find.byType(Row), findsWidgets);
    expect(find.widgetWithText(TextFormField, 'City'), findsNothing);
    await choose(tester, 'Country', 'japan', 'Japan');
    expect(find.text('Japan'), findsOneWidget);
  });

  testWidgets('search ranks name matches above parent-region matches', (
    tester,
  ) async {
    await pumpPicker(
      tester,
      (c) => CountryStateCityPicker(controller: c, initialCountry: 'BD'),
    );
    await tester.tap(find.widgetWithText(TextFormField, 'State'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'dhaka');
    await tester.pumpAndSettle();
    final labels = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(ListView),
            matching: find.byType(Text),
          ),
        )
        .map((t) => t.data)
        .toList();
    // Two "Dhaka" entries (district and division) with their type, first.
    expect(labels.take(4), ['Dhaka', 'District', 'Dhaka', 'Division']);
    expect(labels.length, greaterThan(4)); // districts of Dhaka division
  });

  testWidgets('lists open as a bottom sheet by default', (tester) async {
    await pumpPicker(tester, (c) => CountryStateCityPicker(controller: c));
    await tester.tap(find.widgetWithText(TextFormField, 'Country'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    final sheet = tester.widget<CscSelectionSheet<CountryModel>>(
      find.byType(CscSelectionSheet<CountryModel>),
    );
    expect(sheet.bottomSheetLayout, isTrue);
    expect(sheet.style.borderRadius.bottomLeft, Radius.zero);
    // No close button, and the title sits on the left.
    expect(find.byType(OutlinedButton), findsNothing);
    final title = tester.getRect(find.text('Country').last);
    final sheetRect = tester.getRect(
      find.byType(CscSelectionSheet<CountryModel>),
    );
    expect(title.left - sheetRect.left, lessThan(30));

    // Dismissed by dragging the header down, like any modal bottom sheet.
    await tester.fling(find.text('Country').last, const Offset(0, 600), 2000);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('dragging the list down from the top closes the sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpPicker(tester, (c) => CountryStateCityPicker(controller: c));
    Future<void> open() async {
      await tester.tap(find.widgetWithText(TextFormField, 'Country'));
      await tester.pumpAndSettle();
    }

    await open();
    final list = find.byType(Scrollable).last;
    final position = tester.state<ScrollableState>(list).position;

    // A short drag snaps back open.
    await tester.drag(list, const Offset(0, 60));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);

    // Scrolled down, a downward drag scrolls the list back instead.
    await tester.drag(list, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(0));
    await tester.drag(list, const Offset(0, 150));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);

    // At the top, dragging down past halfway closes it, with no selection.
    await tester.drag(list, const Offset(0, 1000));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).last, const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.widgetWithText(TextFormField, 'Country'), findsOneWidget);

    // A downward fling from the top closes it too.
    await open();
    await tester.fling(
      find.byType(Scrollable).last,
      const Offset(0, 150),
      1500,
    );
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('the bottom sheet can opt back into a close button', (
    tester,
  ) async {
    await pumpPicker(
      tester,
      (c) => CountryStateCityPicker(
        controller: c,
        style: const CscPickerStyle(showCloseButton: true),
      ),
    );
    await tester.tap(find.widgetWithText(TextFormField, 'Country'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Close'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('bottom sheet stays above the keyboard and home indicator', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: 34);
    addTearDown(tester.view.reset);
    await pumpPicker(tester, (c) => CountryStateCityPicker(controller: c));
    await tester.tap(find.widgetWithText(TextFormField, 'Country'));
    await tester.pumpAndSettle();
    final list = find.byType(Scrollable).last;
    expect(tester.getRect(list).bottom, lessThanOrEqualTo(800 - 34));

    tester.view.viewInsets = const FakeViewPadding(bottom: 350);
    await tester.pumpAndSettle();
    expect(tester.getRect(list).bottom, lessThanOrEqualTo(800 - 350));
    expect(tester.getRect(find.byType(TextField).last).top, greaterThan(0));
  });

  testWidgets('dialog mode keeps the list above the keyboard', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpPicker(
      tester,
      (c) => CountryStateCityPicker(controller: c, mode: CscPickerMode.dialog),
    );
    await tester.tap(find.widgetWithText(TextFormField, 'Country'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);

    tester.view.viewInsets = const FakeViewPadding(bottom: 350);
    await tester.pumpAndSettle();
    final close = tester.getRect(find.widgetWithText(OutlinedButton, 'Close'));
    expect(close.bottom, lessThanOrEqualTo(800 - 350));
  });

  testWidgets('showCountryPicker returns the chosen country', (tester) async {
    CountryModel? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async => result = await showCountryPicker(
                  context,
                  repository: repo,
                  showPhoneCode: true,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '+880');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bangladesh'));
    await tester.pumpAndSettle();
    expect(result?.iso2, 'BD');
  });
}
