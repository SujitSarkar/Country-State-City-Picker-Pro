import 'package:flutter/foundation.dart';

/// A currency and the countries that use it, as returned by
/// [CountryStateCityRepository.getCurrencies].
@immutable
class CurrencyModel {
  /// Creates a currency.
  const CurrencyModel({
    required this.code,
    this.name = '',
    this.symbol = '',
    this.countryCodes = const [],
  });

  /// ISO 4217 code, for example `EUR`.
  final String code;

  /// Name, for example `Euro`.
  final String name;

  /// Symbol, for example `€`.
  final String symbol;

  /// ISO2 codes of the countries that use it.
  final List<String> countryCodes;

  @override
  bool operator ==(Object other) =>
      other is CurrencyModel && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'CurrencyModel($code)';
}
