import 'package:material_ui/material_ui.dart';

import '../models/country_model.dart';
import 'csc_labels.dart';

/// Ready-made form validators that use the bundled country data.
abstract final class CscValidators {
  /// Checks a postal code against [country]'s format (see
  /// [CountryModel.isValidPostalCode]).
  ///
  /// Empty text passes, so combine it with your own check for a required
  /// field. A `null` country, or one without a known format, accepts
  /// anything. [message] defaults to [CscLabels.invalidPostalCode].
  ///
  /// ```dart
  /// TextFormField(
  ///   decoration: InputDecoration(hintText: country?.postalCodeFormat),
  ///   validator: CscValidators.postalCode(country),
  /// )
  /// ```
  static FormFieldValidator<String> postalCode(
    CountryModel? country, {
    String? message,
  }) => (value) {
    final code = value?.trim() ?? '';
    if (code.isEmpty || country == null) return null;
    return country.isValidPostalCode(code)
        ? null
        : message ?? const CscLabels().invalidPostalCode;
  };
}
