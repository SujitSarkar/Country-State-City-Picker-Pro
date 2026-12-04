import 'package:country_state_city_pro/country_state_city_pro.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const DemoApp());

/// Showcases the main features of `country_state_city_pro`.
class DemoApp extends StatefulWidget {
  const DemoApp({super.key});

  @override
  State<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<DemoApp> {
  ThemeMode _mode = ThemeMode.system;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Country State City Pro',
      debugShowCheckedModeBanner: false,
      themeMode: _mode,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      home: DefaultTabController(
        length: 4,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Country State City Pro'),
            actions: [
              IconButton(
                tooltip: 'Toggle dark mode',
                icon: const Icon(Icons.brightness_6_outlined),
                onPressed: () {
                  // This context is above MaterialApp, so read the resolved
                  // brightness from the mode and the platform, not Theme.
                  final dark =
                      _mode == ThemeMode.dark ||
                      (_mode == ThemeMode.system &&
                          MediaQuery.platformBrightnessOf(context) ==
                              Brightness.dark);
                  setState(
                    () => _mode = dark ? ThemeMode.light : ThemeMode.dark,
                  );
                },
              ),
            ],
            bottom: const TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: 'Basic'),
                Tab(text: 'Form'),
                Tab(text: 'Customized'),
                Tab(text: 'Standalone'),
              ],
            ),
          ),
          body: const TabBarView(
            children: [
              BasicDemo(),
              FormDemo(),
              CustomizedDemo(),
              StandaloneDemo(),
            ],
          ),
        ),
      ),
    );
  }
}

/// The classic API: three text controllers receive the selected names.
class BasicDemo extends StatefulWidget {
  const BasicDemo({super.key});

  @override
  State<BasicDemo> createState() => _BasicDemoState();
}

class _BasicDemoState extends State<BasicDemo> {
  final _country = TextEditingController();
  final _state = TextEditingController();
  final _city = TextEditingController();
  CityModel? _cityModel;

  @override
  void dispose() {
    _country.dispose();
    _state.dispose();
    _city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final city = _cityModel;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CountryStateCityPicker(
          country: _country,
          state: _state,
          city: _city,
          favoriteCountries: const ['BD', 'IN', 'US'],
          onCityChanged: (c) => setState(() => _cityModel = c),
        ),
        const SizedBox(height: 24),
        ListenableBuilder(
          listenable: Listenable.merge([_country, _state, _city]),
          builder: (context, _) => Text(
            [
              _city.text,
              _state.text,
              _country.text,
            ].where((s) => s.isNotEmpty).join(', '),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (city != null && city.hasCoordinates)
          Text('Lat ${city.latitude}, Lng ${city.longitude}'),
        if (city != null && city.isCustom) const Text('(typed by the user)'),
      ],
    );
  }
}

/// Inside a Form with validation, a bottom sheet, and full models.
class FormDemo extends StatefulWidget {
  const FormDemo({super.key});

  @override
  State<FormDemo> createState() => _FormDemoState();
}

class _FormDemoState extends State<FormDemo> {
  final _formKey = GlobalKey<FormState>();
  final _controller = CountryStateCityController();
  String? _result;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value == null || value.isEmpty) ? 'Required' : null;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final country = _controller.country!;
    final state = _controller.state!;
    final city = _controller.city!;
    setState(() {
      _result =
          '${country.emoji} ${country.name} (${country.iso2}, ${country.dialCode}, '
          '${country.currency})\n'
          '${state.name} ${state.isoCode}\n'
          '${city.name}${city.hasCoordinates ? ' @ ${city.latitude}, ${city.longitude}' : ''}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CountryStateCityPicker(
            controller: _controller,
            showPhoneCode: true,
            countryValidator: _required,
            stateValidator: _required,
            cityValidator: _required,
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 12,
            children: [
              FilledButton(onPressed: _submit, child: const Text('Submit')),
              OutlinedButton(
                onPressed: () => _controller.selectByName(
                  country: 'US',
                  state: 'California',
                  city: 'San Francisco',
                ),
                child: const Text('Prefill'),
              ),
              TextButton(
                onPressed: () {
                  _controller.clear();
                  setState(() => _result = null);
                },
                child: const Text('Reset'),
              ),
            ],
          ),
          if (_result != null) ...[const SizedBox(height: 16), Text(_result!)],
        ],
      ),
    );
  }
}

/// Fixed country, translations, custom styles and a horizontal layout.
class CustomizedDemo extends StatelessWidget {
  const CustomizedDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final decoration = InputDecoration(
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      border: const OutlineInputBorder(borderSide: BorderSide.none),
      isDense: true,
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Country fixed to India',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        CountryStateCityPicker(
          initialCountry: 'IN',
          showCountry: false,
          direction: Axis.horizontal,
          textFieldDecoration: decoration,
        ),
        const SizedBox(height: 32),
        Text(
          'French labels and country names',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        CountryStateCityPicker(
          countryNameLocale: 'fr',
          labels: const CscLabels(
            countryLabel: 'Pays',
            stateLabel: 'Région',
            cityLabel: 'Ville',
            countryHint: 'Choisir un pays',
            stateHint: 'Choisir une région',
            cityHint: 'Choisir une ville',
            searchHint: 'Rechercher...',
            noResults: 'Aucun résultat',
            close: 'Fermer',
            useCustom: 'Utiliser « {value} »',
            selectCountryFirst: "Choisissez d'abord un pays",
            selectStateFirst: "Choisissez d'abord une région",
          ),
          mode: CscPickerMode.centerDialog,
        ),
        const SizedBox(height: 32),
        Text(
          'North America only, top dialog, custom styles',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        CountryStateCityPicker(
          countryFilter: const ['US', 'CA', 'MX'],
          mode: CscPickerMode.dialog,
          textStyle: TextStyle(
            color: scheme.primary,
            fontWeight: FontWeight.w600,
          ),
          style: CscPickerStyle(
            backgroundColor: scheme.primaryContainer,
            itemTextStyle: TextStyle(
              color: scheme.onPrimaryContainer,
              fontSize: 17,
            ),
            titleStyle: TextStyle(
              color: scheme.onPrimaryContainer,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            showDividers: true,
          ),
        ),
      ],
    );
  }
}

/// A country list on its own (phone prefix) and direct data queries.
class StandaloneDemo extends StatefulWidget {
  const StandaloneDemo({super.key});

  @override
  State<StandaloneDemo> createState() => _StandaloneDemoState();
}

class _StandaloneDemoState extends State<StandaloneDemo> {
  CountryModel? _country;
  String _query = '';

  Future<void> _lookup() async {
    final repo = CountryStateCityRepository.instance;
    final japan = await repo.findCountry('JP');
    final states = await repo.getStates(japan!);
    final tokyo = states.firstWhere(
      (s) => s.name.startsWith('Tokyo'),
      orElse: () => states.first,
    );
    final cities = await repo.getCities(tokyo);
    if (!mounted) return;
    setState(() {
      _query =
          '${japan.emoji} ${japan.name}: ${states.length} prefectures, '
          '${cities.length} places in ${tokyo.name}, capital ${japan.capital}, '
          'time zone ${japan.timezones.first}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final country = _country;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          spacing: 12,
          children: [
            OutlinedButton(
              onPressed: () async {
                final picked = await showCountryPicker(
                  context,
                  selected: _country,
                  showPhoneCode: true,
                  favoriteCountries: const ['BD', 'IN'],
                );
                if (picked != null) setState(() => _country = picked);
              },
              child: Text(
                country == null
                    ? 'Code'
                    : '${country.emoji} ${country.dialCode}',
              ),
            ),
            const Expanded(
              child: TextField(
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone number',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        FilledButton.tonal(
          onPressed: _lookup,
          child: const Text('Query the data directly'),
        ),
        const SizedBox(height: 12),
        Text(_query),
      ],
    );
  }
}
