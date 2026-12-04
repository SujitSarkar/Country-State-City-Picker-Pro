import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/country_model.dart';

/// Builds the flag shown next to a country, for example from an image
/// package. Return any widget about 24 logical pixels wide.
typedef CscFlagBuilder = Widget Function(
  BuildContext context,
  CountryModel country,
);

/// The default flag: the emoji where the platform draws flag emojis, and a
/// small ISO-code badge on the web and Windows, which do not (Windows has
/// no flag emojis; Flutter web would need a ~10 MB emoji font).
class CountryFlag extends StatelessWidget {
  /// Creates the flag of [country].
  const CountryFlag(this.country, {super.key, this.size = 22});

  /// The country whose flag is shown.
  final CountryModel country;

  /// Font size of the emoji; the badge scales with it.
  final double size;

  /// Whether this platform shows flag emojis.
  static bool get emojiFlagsSupported =>
      !kIsWeb && defaultTargetPlatform != TargetPlatform.windows;

  @override
  Widget build(BuildContext context) {
    if (emojiFlagsSupported && country.emoji.isNotEmpty) {
      return ExcludeSemantics(
        child: Text(country.emoji, style: TextStyle(fontSize: size)),
      );
    }
    return CscCodeBadge(country.iso2, size: size);
  }
}

/// A small rounded badge showing a short code such as `BD` or `EUR`; the
/// flag fallback on the web and Windows, and the currency marker in
/// [showCurrencyPicker].
class CscCodeBadge extends StatelessWidget {
  /// Creates a badge showing [code].
  const CscCodeBadge(this.code, {super.key, this.size = 22});

  /// The text shown.
  final String code;

  /// Reference size; the text is half of it.
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Container(
          // A minimum rather than a fixed width, so large text still fits.
          constraints: BoxConstraints(minWidth: size * 1.45),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            code,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: size * 0.5,
              fontWeight: FontWeight.w700,
              color: scheme.onSecondaryContainer,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}
