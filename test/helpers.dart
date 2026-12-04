import 'dart:io';

import 'package:country_state_city_pro/country_state_city_pro.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Reads the package's own `assets/data` from disk synchronously.
///
/// Widget tests run under fake time, where real file I/O and isolates never
/// complete; a synchronous bundle and in-place decoding avoid both.
class DiskAssetBundle extends AssetBundle {
  @override
  Future<ByteData> load(String key) {
    final file = File(key);
    if (!file.existsSync()) throw FlutterError('Asset not found: $key');
    final bytes = file.readAsBytesSync();
    return SynchronousFuture(ByteData.sublistView(bytes));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) {
    final file = File(key);
    if (!file.existsSync()) throw FlutterError('Asset not found: $key');
    return SynchronousFuture(file.readAsStringSync());
  }

  @override
  Future<T> loadStructuredData<T>(
    String key,
    Future<T> Function(String value) parser,
  ) async => parser(await loadString(key));
}

/// A repository over the package's own data, usable in any kind of test.
CountryStateCityRepository testRepository() => CountryStateCityRepository(
  bundle: DiskAssetBundle(),
  assetPrefix: 'assets/data',
  decodeInBackground: false,
);
