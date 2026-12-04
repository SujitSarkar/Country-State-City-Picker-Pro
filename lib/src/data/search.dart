const String _from =
    'àáâãäåāăąçćčďđèéêëēėęěğìíîïīįıľłñńňòóôõöøōőřśšşșťțùúûüūůűųýÿžźż';
const String _to =
    'aaaaaaaaacccddeeeeeeeegiiiiiiillnnnoooooooorssssttuuuuuuuuyyzzz';

/// Lowercases [input] and strips common Latin diacritics, so that a search
/// for `mexico` matches `México` and `istanbul` matches `İstanbul`.
///
/// Characters outside the Latin range are kept as they are, so searching in
/// other scripts still works.
String foldForSearch(String input) {
  final lower = input.toLowerCase();
  final out = StringBuffer();
  for (final rune in lower.runes) {
    // `İ`.toLowerCase() is `i` + combining dot (U+0307): drop the mark.
    if (rune == 0x0307) continue;
    final ch = String.fromCharCode(rune);
    if (ch == 'ß') {
      out.write('ss');
      continue;
    }
    final i = _from.indexOf(ch);
    out.write(i >= 0 ? _to[i] : ch);
  }
  return out.toString().trim();
}
