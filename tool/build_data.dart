// Regenerates the bundled location data in `assets/data/` from a local copy of
// the dr5hn "countries-states-cities-database" (ODbL-1.0).
//
// Usage:
//   dart run tool/build_data.dart <path-to-dr5hn-download> [tool/legacy]
//       [--version <release-tag>]
//
// The download directory must contain:
//   countries.json   json/countries.json from the upstream repository
//   states.json      json/states.json from the upstream repository
//
// With --version, the release tag is also written to
// `CountryStateCityRepository.dataVersion` and to [dataVersion] below.
//   cities.csv       csv-cities.csv.gz from the upstream release, unzipped
//
// Output:
//   assets/data/countries.json        one object per country
//   assets/data/states.json           compact rows, see [_stateRow]
//   assets/data/cities/<ISO2>.json    compact rows grouped by state id
//
// Every subdivision is kept. A state that has child states but no cities of
// its own (for example an Italian region whose cities belong to its
// provinces) is marked as a grouping row, so the default list shows the level
// cities attach to, and apps can still choose the top level.
//
// Countries also get postal code patterns, time zone names and the bounding
// box of their cities (used by `nearestCity`).
//
// When a legacy directory is given (the pre-1.0 data of this package, kept in
// `tool/legacy/`), cities from it that dr5hn does not have are added to the
// matching dr5hn state, so no country loses coverage. Those cities have no
// coordinates and get ids above [legacyIdOffset].

import 'dart:convert';
import 'dart:io';

/// Upstream release the bundled data was built from. Keep in sync with
/// `CountryStateCityRepository.dataVersion` when regenerating.
const String dataVersion = 'v5.2.0-export.1';

/// Ids of cities merged from the legacy data are `legacyIdOffset + oldId`.
const int legacyIdOffset = 10000000;

void main(List<String> arguments) {
  final args = [...arguments];
  String? version;
  final versionAt = args.indexOf('--version');
  if (versionAt >= 0) {
    if (versionAt + 1 >= args.length) _usage();
    version = args[versionAt + 1];
    args.removeRange(versionAt, versionAt + 2);
  }
  if (args.isEmpty || args.length > 2) _usage();
  final src = Directory(args.first);
  final legacy = args.length == 2 ? Directory(args[1]) : null;
  final out = Directory('assets/data');
  final citiesOut = Directory('assets/data/cities');
  if (citiesOut.existsSync()) citiesOut.deleteSync(recursive: true);
  citiesOut.createSync(recursive: true);

  final countries = (jsonDecode(
    File('${src.path}/countries.json').readAsStringSync(),
  ) as List).cast<Map<String, dynamic>>();
  final states = (jsonDecode(
    File('${src.path}/states.json').readAsStringSync(),
  ) as List).cast<Map<String, dynamic>>();
  final cities = _readCsv(File('${src.path}/cities.csv'));

  // Which states carry cities, and which have children.
  final stateHasCities = <String>{};
  for (final c in cities) {
    stateHasCities.add(c['state_id']!);
  }
  final stateHasChildren = <String>{};
  for (final s in states) {
    final parent = s['parent_id'];
    if (parent != null) stateHasChildren.add('$parent');
  }
  final statesById = {for (final s in states) '${s['id']}': s};

  /// Whether cities attach to [s] (or could: it has no children either).
  bool bearsCities(Map<String, dynamic> s) {
    final id = '${s['id']}';
    return stateHasCities.contains(id) || !stateHasChildren.contains(id);
  }

  final keptStates = [...states]
    ..sort((a, b) {
      final byCountry = (a['country_id'] as int).compareTo(
        b['country_id'] as int,
      );
      if (byCountry != 0) return byCountry;
      final byName = _sortKey(a['name'] as String)
          .compareTo(_sortKey(b['name'] as String));
      if (byName != 0) return byName;
      // Same name (Dhaka district and Dhaka division): the more specific
      // subdivision first, so lookups by name find it. List.sort is not
      // stable, so finish with the id to keep the output reproducible.
      final aChild = a['parent_id'] != null ? 0 : 1;
      final bChild = b['parent_id'] != null ? 0 : 1;
      if (aChild != bChild) return aChild.compareTo(bChild);
      return (a['id'] as int).compareTo(b['id'] as int);
    });
  final keptStateIds = {
    for (final s in keptStates)
      if (bearsCities(s)) '${s['id']}',
  };
  final cityBearingStates = [
    for (final s in keptStates)
      if (bearsCities(s)) s,
  ];

  // states.json: [id, name, countryId, stateCode, type, lat, lng, parentName,
  //               parentId, groupOnly]
  final stateRows = [
    for (final s in keptStates)
      _stateRow(s, statesById, group: !bearsCities(s)),
  ];
  _writeJson(File('${out.path}/states.json'), stateRows);

  // cities/<ISO2>.json: {"<stateId>": [[id, name, lat, lng], ...]}
  final byCountry = <String, Map<String, List<List<Object?>>>>{};
  var cityCount = 0;
  for (final c in cities) {
    final stateId = c['state_id']!;
    if (!keptStateIds.contains(stateId)) continue;
    final byState = byCountry.putIfAbsent(c['country_code']!, () => {});
    byState.putIfAbsent(stateId, () => []).add([
      int.parse(c['id']!),
      c['name'],
      _coord(c['latitude']),
      _coord(c['longitude']),
    ]);
    cityCount++;
  }
  var legacyCount = 0;
  if (legacy != null) {
    legacyCount = _mergeLegacy(legacy, countries, cityBearingStates, byCountry);
    cityCount += legacyCount;
  }
  for (final entry in byCountry.entries) {
    for (final list in entry.value.values) {
      list.sort(
        (a, b) => _sortKey(a[1] as String).compareTo(_sortKey(b[1] as String)),
      );
    }
    _writeJson(File('${citiesOut.path}/${entry.key}.json'), entry.value);
  }

  // countries.json
  final countryRows = [
    for (final c
        in countries..sort(
          (a, b) =>
              _sortKey(a['name'] as String)
                  .compareTo(_sortKey(b['name'] as String)),
        ))
      {
        'id': c['id'],
        'name': c['name'],
        'iso2': c['iso2'],
        'iso3': c['iso3'],
        'numeric_code': c['numeric_code'],
        'phone_code': c['phonecode'],
        'capital': c['capital'],
        'currency': c['currency'],
        'currency_name': c['currency_name'],
        'currency_symbol': c['currency_symbol'],
        'tld': c['tld'],
        'native': c['native'],
        'region': c['region'],
        'subregion': c['subregion'],
        'nationality': c['nationality'],
        'lat': _coord(c['latitude']),
        'lng': _coord(c['longitude']),
        'emoji': c['emoji'],
        'timezones': [
          for (final t in (c['timezones'] as List? ?? const []))
            {
              'zone': t['zoneName'],
              'offset': t['gmtOffsetName'],
              'abbr': t['abbreviation'],
              'name': t['tzName'],
            },
        ],
        'translations': c['translations'],
        'postal_format': ?_text(c['postal_code_format']),
        'postal_regex': ?_text(c['postal_code_regex']),
        'bbox': ?_bbox(byCountry[c['iso2']]),
      },
  ];
  _writeJson(File('${out.path}/countries.json'), countryRows);

  if (version != null) _writeVersion(version);

  stdout.writeln(
    'countries: ${countryRows.length}, states: ${stateRows.length}, '
    'cities: $cityCount ($legacyCount from legacy) in ${byCountry.length} files',
  );
}

/// Adds legacy cities that are missing from dr5hn. Returns how many were added.
int _mergeLegacy(
  Directory legacy,
  List<Map<String, dynamic>> countries,
  List<Map<String, dynamic>> keptStates,
  Map<String, Map<String, List<List<Object?>>>> byCountry,
) {
  List<Map<String, dynamic>> read(String name) =>
      (jsonDecode(File('${legacy.path}/$name').readAsStringSync()) as List)
          .cast<Map<String, dynamic>>();
  final oldCountries = read('country.json');
  final oldStates = read('state.json');
  final oldCities = read('city.json');

  final iso2s = {for (final c in countries) c['iso2'] as String};
  final oldCountryIso = {
    for (final c in oldCountries) c['id'] as String: c['sortname'] as String,
  };
  // New states by country ISO2 and folded name (with and without suffix).
  final newStateByKey = <String, Map<String, dynamic>>{};
  for (final s in keptStates) {
    final iso = s['country_code'] as String;
    for (final key in _nameKeys(s['name'] as String)) {
      newStateByKey.putIfAbsent('$iso|$key', () => s);
    }
  }
  final oldStateTarget = <String, Map<String, dynamic>>{};
  for (final s in oldStates) {
    final iso = oldCountryIso[s['country_id']];
    if (iso == null || !iso2s.contains(iso)) continue;
    for (final key in _nameKeys(s['name'] as String)) {
      final match = newStateByKey['$iso|$key'];
      if (match != null) {
        oldStateTarget[s['id'] as String] = match;
        break;
      }
    }
  }

  // Existing city names per new state, folded.
  final existing = <String, Set<String>>{};
  for (final byState in byCountry.values) {
    for (final entry in byState.entries) {
      existing[entry.key] = {for (final c in entry.value) _fold('${c[1]}')};
    }
  }

  // Ids of new states by country ISO2 and exact folded name.
  final stateIdsByName = <String, Set<int>>{};
  for (final s in keptStates) {
    final key = '${s['country_code']}|${_fold(s['name'] as String)}';
    stateIdsByName.putIfAbsent(key, () => <int>{}).add(s['id'] as int);
  }

  final seenIds = <String>{};
  var added = 0;
  for (final c in oldCities) {
    if (!seenIds.add(c['id'] as String)) continue;
    final target = oldStateTarget[c['state_id']];
    if (target == null) continue;
    final stateId = '${target['id']}';
    final name = (c['name'] as String).trim();
    final folded = _fold(name);
    // A legacy city named like another state of the country (e.g. Konya
    // under a different Turkish province) comes from the old data's
    // different boundaries: it would be misplaced, so skip it.
    final sameName = stateIdsByName['${target['country_code']}|$folded'];
    if (sameName != null && !sameName.contains(target['id'] as int)) continue;
    final names = existing.putIfAbsent(stateId, () => <String>{});
    if (folded.isEmpty || !names.add(folded)) continue;
    byCountry
        .putIfAbsent(target['country_code'] as String, () => {})
        .putIfAbsent(stateId, () => [])
        .add([legacyIdOffset + int.parse(c['id'] as String), name, null, null]);
    added++;
  }
  return added;
}

const _suffixes = [
  ' province',
  ' region',
  ' district',
  ' state',
  ' division',
  ' county',
  ' governorate',
  ' oblast',
  ' prefecture',
  ' department',
];

Iterable<String> _nameKeys(String name) sync* {
  final lower = name.toLowerCase();
  yield _fold(lower);
  for (final suffix in _suffixes) {
    if (lower.endsWith(suffix)) {
      yield _fold(lower.substring(0, lower.length - suffix.length));
    }
  }
}

const _from = 'àáâãäåāăąçćčďđèéêëēėęěğìíîïīįıľłñńňòóôõöøōőřśšşșťțùúûüūůűųýÿžźż';
const _to = 'aaaaaaaaacccddeeeeeeeegiiiiiiillnnnoooooooorssssttuuuuuuuuyyzzz';

/// Sort key: lowercase with common Latin diacritics removed, so `Córdoba`
/// sorts next to `Cordillera` rather than after `Z`.
String _sortKey(String input) {
  final out = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    final ch = String.fromCharCode(rune);
    final i = _from.indexOf(ch);
    out.write(i >= 0 ? _to[i] : ch);
  }
  return out.toString();
}

/// Lowercase, strips common Latin diacritics and anything not a letter/digit.
String _fold(String input) {
  final out = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    var ch = String.fromCharCode(rune);
    final i = _from.indexOf(ch);
    if (i >= 0) ch = _to[i];
    if (ch == 'ß') ch = 'ss';
    if (RegExp(r'[a-z0-9]').hasMatch(ch) || rune > 0x24F) out.write(ch);
  }
  return out.toString();
}

List<Object?> _stateRow(
  Map<String, dynamic> s,
  Map<String, Map<String, dynamic>> statesById, {
  required bool group,
}) {
  final parent = s['parent_id'] == null
      ? null
      : statesById['${s['parent_id']}'];
  return [
    s['id'],
    s['name'],
    s['country_id'],
    s['iso2'],
    s['type'],
    _coord(s['latitude']),
    _coord(s['longitude']),
    parent?['name'],
    parent?['id'],
    if (group) 1,
  ];
}

Never _usage() {
  stderr.writeln(
    'Usage: dart run tool/build_data.dart <dr5hn-dir> [legacy-dir] '
    '[--version <release-tag>]',
  );
  exit(64);
}

String? _text(Object? value) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? null : text;
}

/// `[minLat, minLng, maxLat, maxLng]` of the cities with coordinates.
///
/// When the cities straddle the antimeridian (Fiji, Russia, the US with the
/// Aleutians), longitudes are taken in 0..360 where that gives the narrower
/// box, so `maxLng` can exceed 180.
List<double>? _bbox(Map<String, List<List<Object?>>>? byState) {
  if (byState == null) return null;
  var minLat = 90.0, maxLat = -90.0;
  var minLng = 180.0, maxLng = -180.0;
  var minWrapped = 360.0, maxWrapped = 0.0;
  var any = false;
  for (final list in byState.values) {
    for (final c in list) {
      final lat = c[2] as double?, lng = c[3] as double?;
      if (lat == null || lng == null) continue;
      any = true;
      if (lat < minLat) minLat = lat;
      if (lat > maxLat) maxLat = lat;
      if (lng < minLng) minLng = lng;
      if (lng > maxLng) maxLng = lng;
      final wrapped = lng < 0 ? lng + 360 : lng;
      if (wrapped < minWrapped) minWrapped = wrapped;
      if (wrapped > maxWrapped) maxWrapped = wrapped;
    }
  }
  if (!any) return null;
  if (maxWrapped - minWrapped < maxLng - minLng) {
    minLng = minWrapped;
    maxLng = maxWrapped;
  }
  double round(double v) => double.parse(v.toStringAsFixed(2));
  return [round(minLat), round(minLng), round(maxLat), round(maxLng)];
}

/// Writes [version] into the Dart constants that name the data release.
void _writeVersion(String version) {
  for (final path in [
    'lib/src/data/country_state_city_repository.dart',
    'tool/build_data.dart',
  ]) {
    final file = File(path);
    final source = file.readAsStringSync();
    final updated = source.replaceFirst(
      RegExp(r"dataVersion = '[^']*';"),
      "dataVersion = '$version';",
    );
    file.writeAsStringSync(updated);
  }
}

/// Rounds a coordinate to 4 decimals (about 11 m), which is plenty for a
/// city-level picker and keeps the assets small.
double? _coord(Object? value) {
  final parsed = value == null ? null : double.tryParse('$value');
  if (parsed == null) return null;
  return double.parse(parsed.toStringAsFixed(4));
}

void _writeJson(File file, Object data) {
  file.writeAsStringSync(jsonEncode(data));
}

/// Minimal RFC 4180 CSV reader: quoted fields, escaped quotes, embedded
/// commas and newlines.
List<Map<String, String>> _readCsv(File file) {
  final text = file.readAsStringSync();
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var inQuotes = false;
  for (var i = 0; i < text.length; i++) {
    final ch = text[i];
    if (inQuotes) {
      if (ch == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        field.write(ch);
      }
    } else if (ch == '"') {
      inQuotes = true;
    } else if (ch == ',') {
      row.add(field.toString());
      field.clear();
    } else if (ch == '\n' || ch == '\r') {
      if (ch == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      row.add(field.toString());
      field.clear();
      rows.add(row);
      row = <String>[];
    } else {
      field.write(ch);
    }
  }
  if (field.isNotEmpty || row.isNotEmpty) {
    row.add(field.toString());
    rows.add(row);
  }
  final header = rows.first;
  return [
    for (final r in rows.skip(1))
      if (r.length == header.length)
        {for (var i = 0; i < header.length; i++) header[i]: r[i]},
  ];
}
