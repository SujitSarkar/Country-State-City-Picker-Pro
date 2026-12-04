import 'package:material_ui/material_ui.dart';

/// Every piece of text the picker shows.
///
/// By default the picker follows the app's locale with
/// [CscLabels.forLocale], which has translations for
/// [CscLabels.supportedLanguages] and falls back to English. Override any
/// text to rename fields or add a language:
///
/// ```dart
/// CountryStateCityPicker(
///   labels: CscLabels.forLocale(const Locale('fr')).copyWith(
///     stateLabel: 'Province',
///   ),
/// )
/// ```
@immutable
class CscLabels {
  /// Creates a set of labels; every value has an English default.
  const CscLabels({
    this.countryLabel = 'Country',
    this.stateLabel = 'State',
    this.cityLabel = 'City',
    this.countryHint = 'Select country',
    this.stateHint = 'Select state',
    this.cityHint = 'Select city',
    this.countryTitle,
    this.stateTitle,
    this.cityTitle,
    this.searchHint = 'Search here...',
    this.noResults = 'No results found',
    this.close = 'Close',
    this.useCustom = 'Use "{value}"',
    this.selectCountryFirst = 'Select a country first',
    this.selectStateFirst = 'Select a state first',
    this.loading = 'Loading...',
    this.clear = 'Clear',
    this.typeToAdd = 'Type to add your own',
    this.phoneLabel = 'Phone number',
    this.invalidPhone = 'Enter a valid phone number',
    this.invalidPostalCode = 'Enter a valid postal code',
    this.currencyTitle = 'Currency',
    this.timezoneTitle = 'Time zone',
    this.countryCode = 'Country code',
  });

  /// Built-in labels for [locale]'s language, or English when it is not one
  /// of [supportedLanguages].
  factory CscLabels.forLocale(Locale locale) =>
      _presets[locale.languageCode] ?? const CscLabels();

  /// Built-in labels for the app's current locale (see [forLocale]).
  factory CscLabels.of(BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context);
    return locale == null ? const CscLabels() : CscLabels.forLocale(locale);
  }

  /// Language codes with built-in labels.
  static const List<String> supportedLanguages = [
    'en',
    'es',
    'fr',
    'de',
    'pt',
    'ar',
    'hi',
    'bn',
    'zh',
    'ja',
    'ru',
    'tr',
  ];

  /// Label of the country field.
  final String countryLabel;

  /// Label of the state field.
  final String stateLabel;

  /// Label of the city field.
  final String cityLabel;

  /// Hint of the empty country field.
  final String countryHint;

  /// Hint of the empty state field.
  final String stateHint;

  /// Hint of the empty city field.
  final String cityHint;

  /// Title of the country list; defaults to [countryLabel].
  final String? countryTitle;

  /// Title of the state list; defaults to [stateLabel].
  final String? stateTitle;

  /// Title of the city list; defaults to [cityLabel].
  final String? cityTitle;

  /// Hint of the search box in the list.
  final String searchHint;

  /// Shown when the search matches nothing.
  final String noResults;

  /// Text of the close button.
  final String close;

  /// Entry that keeps typed-in text; `{value}` is replaced by the text.
  final String useCustom;

  /// Message when the state field is tapped with no country selected.
  final String selectCountryFirst;

  /// Message when the city field is tapped with no state selected.
  final String selectStateFirst;

  /// Shown while a list is loading.
  final String loading;

  /// Tooltip of the clear buttons.
  final String clear;

  /// Shown in an empty list where typed-in entries are allowed.
  final String typeToAdd;

  /// Label of [CscPhoneField].
  final String phoneLabel;

  /// Error of [CscPhoneField] for a number of the wrong length.
  final String invalidPhone;

  /// Error of [CscValidators.postalCode].
  final String invalidPostalCode;

  /// Title of the currency list.
  final String currencyTitle;

  /// Title of the time zone list.
  final String timezoneTitle;

  /// Tooltip of the dialing-code button of [CscPhoneField].
  final String countryCode;

  /// Title of the country list.
  String get resolvedCountryTitle => countryTitle ?? countryLabel;

  /// Title of the state list.
  String get resolvedStateTitle => stateTitle ?? stateLabel;

  /// Title of the city list.
  String get resolvedCityTitle => cityTitle ?? cityLabel;

  /// Returns a copy with the given values replaced.
  CscLabels copyWith({
    String? countryLabel,
    String? stateLabel,
    String? cityLabel,
    String? countryHint,
    String? stateHint,
    String? cityHint,
    String? countryTitle,
    String? stateTitle,
    String? cityTitle,
    String? searchHint,
    String? noResults,
    String? close,
    String? useCustom,
    String? selectCountryFirst,
    String? selectStateFirst,
    String? loading,
    String? clear,
    String? typeToAdd,
    String? phoneLabel,
    String? invalidPhone,
    String? invalidPostalCode,
    String? currencyTitle,
    String? timezoneTitle,
    String? countryCode,
  }) => CscLabels(
    countryLabel: countryLabel ?? this.countryLabel,
    stateLabel: stateLabel ?? this.stateLabel,
    cityLabel: cityLabel ?? this.cityLabel,
    countryHint: countryHint ?? this.countryHint,
    stateHint: stateHint ?? this.stateHint,
    cityHint: cityHint ?? this.cityHint,
    countryTitle: countryTitle ?? this.countryTitle,
    stateTitle: stateTitle ?? this.stateTitle,
    cityTitle: cityTitle ?? this.cityTitle,
    searchHint: searchHint ?? this.searchHint,
    noResults: noResults ?? this.noResults,
    close: close ?? this.close,
    useCustom: useCustom ?? this.useCustom,
    selectCountryFirst: selectCountryFirst ?? this.selectCountryFirst,
    selectStateFirst: selectStateFirst ?? this.selectStateFirst,
    loading: loading ?? this.loading,
    clear: clear ?? this.clear,
    typeToAdd: typeToAdd ?? this.typeToAdd,
    phoneLabel: phoneLabel ?? this.phoneLabel,
    invalidPhone: invalidPhone ?? this.invalidPhone,
    invalidPostalCode: invalidPostalCode ?? this.invalidPostalCode,
    currencyTitle: currencyTitle ?? this.currencyTitle,
    timezoneTitle: timezoneTitle ?? this.timezoneTitle,
    countryCode: countryCode ?? this.countryCode,
  );

  @override
  bool operator ==(Object other) =>
      other is CscLabels &&
      other.countryLabel == countryLabel &&
      other.stateLabel == stateLabel &&
      other.cityLabel == cityLabel &&
      other.countryHint == countryHint &&
      other.stateHint == stateHint &&
      other.cityHint == cityHint &&
      other.countryTitle == countryTitle &&
      other.stateTitle == stateTitle &&
      other.cityTitle == cityTitle &&
      other.searchHint == searchHint &&
      other.noResults == noResults &&
      other.close == close &&
      other.useCustom == useCustom &&
      other.selectCountryFirst == selectCountryFirst &&
      other.selectStateFirst == selectStateFirst &&
      other.loading == loading &&
      other.clear == clear &&
      other.typeToAdd == typeToAdd &&
      other.phoneLabel == phoneLabel &&
      other.invalidPhone == invalidPhone &&
      other.invalidPostalCode == invalidPostalCode &&
      other.currencyTitle == currencyTitle &&
      other.timezoneTitle == timezoneTitle &&
      other.countryCode == countryCode;

  @override
  int get hashCode => Object.hashAll([
    countryLabel,
    stateLabel,
    cityLabel,
    countryHint,
    stateHint,
    cityHint,
    countryTitle,
    stateTitle,
    cityTitle,
    searchHint,
    noResults,
    close,
    useCustom,
    selectCountryFirst,
    selectStateFirst,
    loading,
    clear,
    typeToAdd,
    phoneLabel,
    invalidPhone,
    invalidPostalCode,
    currencyTitle,
    timezoneTitle,
    countryCode,
  ]);
}

const Map<String, CscLabels> _presets = {
  'en': CscLabels(),
  'es': CscLabels(
    countryLabel: 'País',
    stateLabel: 'Estado',
    cityLabel: 'Ciudad',
    countryHint: 'Selecciona un país',
    stateHint: 'Selecciona un estado',
    cityHint: 'Selecciona una ciudad',
    searchHint: 'Buscar...',
    noResults: 'No se encontraron resultados',
    close: 'Cerrar',
    useCustom: 'Usar «{value}»',
    selectCountryFirst: 'Primero selecciona un país',
    selectStateFirst: 'Primero selecciona un estado',
    loading: 'Cargando...',
    clear: 'Borrar',
    typeToAdd: 'Escribe para añadir el tuyo',
    phoneLabel: 'Número de teléfono',
    invalidPhone: 'Introduce un número de teléfono válido',
    invalidPostalCode: 'Introduce un código postal válido',
    currencyTitle: 'Moneda',
    timezoneTitle: 'Zona horaria',
    countryCode: 'Código de país',
  ),
  'fr': CscLabels(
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
    loading: 'Chargement...',
    clear: 'Effacer',
    typeToAdd: 'Saisissez pour ajouter le vôtre',
    phoneLabel: 'Numéro de téléphone',
    invalidPhone: 'Saisissez un numéro de téléphone valide',
    invalidPostalCode: 'Saisissez un code postal valide',
    currencyTitle: 'Devise',
    timezoneTitle: 'Fuseau horaire',
    countryCode: 'Indicatif du pays',
  ),
  'de': CscLabels(
    countryLabel: 'Land',
    stateLabel: 'Region',
    cityLabel: 'Stadt',
    countryHint: 'Land auswählen',
    stateHint: 'Region auswählen',
    cityHint: 'Stadt auswählen',
    searchHint: 'Suchen...',
    noResults: 'Keine Ergebnisse gefunden',
    close: 'Schließen',
    useCustom: '„{value}“ verwenden',
    selectCountryFirst: 'Wählen Sie zuerst ein Land',
    selectStateFirst: 'Wählen Sie zuerst eine Region',
    loading: 'Wird geladen...',
    clear: 'Löschen',
    typeToAdd: 'Tippen, um einen eigenen Eintrag hinzuzufügen',
    phoneLabel: 'Telefonnummer',
    invalidPhone: 'Geben Sie eine gültige Telefonnummer ein',
    invalidPostalCode: 'Geben Sie eine gültige Postleitzahl ein',
    currencyTitle: 'Währung',
    timezoneTitle: 'Zeitzone',
    countryCode: 'Ländervorwahl',
  ),
  'pt': CscLabels(
    countryLabel: 'País',
    stateLabel: 'Estado',
    cityLabel: 'Cidade',
    countryHint: 'Selecione um país',
    stateHint: 'Selecione um estado',
    cityHint: 'Selecione uma cidade',
    searchHint: 'Pesquisar...',
    noResults: 'Nenhum resultado encontrado',
    close: 'Fechar',
    useCustom: 'Usar "{value}"',
    selectCountryFirst: 'Selecione um país primeiro',
    selectStateFirst: 'Selecione um estado primeiro',
    loading: 'Carregando...',
    clear: 'Limpar',
    typeToAdd: 'Digite para adicionar o seu',
    phoneLabel: 'Número de telefone',
    invalidPhone: 'Digite um número de telefone válido',
    invalidPostalCode: 'Digite um código postal válido',
    currencyTitle: 'Moeda',
    timezoneTitle: 'Fuso horário',
    countryCode: 'Código do país',
  ),
  'ar': CscLabels(
    countryLabel: 'الدولة',
    stateLabel: 'المنطقة',
    cityLabel: 'المدينة',
    countryHint: 'اختر الدولة',
    stateHint: 'اختر المنطقة',
    cityHint: 'اختر المدينة',
    searchHint: 'ابحث هنا...',
    noResults: 'لا توجد نتائج',
    close: 'إغلاق',
    useCustom: 'استخدام "{value}"',
    selectCountryFirst: 'اختر الدولة أولاً',
    selectStateFirst: 'اختر المنطقة أولاً',
    loading: 'جارٍ التحميل...',
    clear: 'مسح',
    typeToAdd: 'اكتب لإضافة اسم جديد',
    phoneLabel: 'رقم الهاتف',
    invalidPhone: 'أدخل رقم هاتف صالحاً',
    invalidPostalCode: 'أدخل رمزاً بريدياً صالحاً',
    currencyTitle: 'العملة',
    timezoneTitle: 'المنطقة الزمنية',
    countryCode: 'رمز الدولة',
  ),
  'hi': CscLabels(
    countryLabel: 'देश',
    stateLabel: 'राज्य',
    cityLabel: 'शहर',
    countryHint: 'देश चुनें',
    stateHint: 'राज्य चुनें',
    cityHint: 'शहर चुनें',
    searchHint: 'यहाँ खोजें...',
    noResults: 'कोई परिणाम नहीं मिला',
    close: 'बंद करें',
    useCustom: '"{value}" का उपयोग करें',
    selectCountryFirst: 'पहले देश चुनें',
    selectStateFirst: 'पहले राज्य चुनें',
    loading: 'लोड हो रहा है...',
    clear: 'साफ़ करें',
    typeToAdd: 'अपना जोड़ने के लिए टाइप करें',
    phoneLabel: 'फ़ोन नंबर',
    invalidPhone: 'मान्य फ़ोन नंबर दर्ज करें',
    invalidPostalCode: 'मान्य पिन कोड दर्ज करें',
    currencyTitle: 'मुद्रा',
    timezoneTitle: 'समय क्षेत्र',
    countryCode: 'देश कोड',
  ),
  'bn': CscLabels(
    countryLabel: 'দেশ',
    stateLabel: 'অঞ্চল',
    cityLabel: 'শহর',
    countryHint: 'দেশ নির্বাচন করুন',
    stateHint: 'অঞ্চল নির্বাচন করুন',
    cityHint: 'শহর নির্বাচন করুন',
    searchHint: 'এখানে খুঁজুন...',
    noResults: 'কোনো ফলাফল পাওয়া যায়নি',
    close: 'বন্ধ করুন',
    useCustom: '"{value}" ব্যবহার করুন',
    selectCountryFirst: 'আগে একটি দেশ নির্বাচন করুন',
    selectStateFirst: 'আগে একটি অঞ্চল নির্বাচন করুন',
    loading: 'লোড হচ্ছে...',
    clear: 'মুছুন',
    typeToAdd: 'নিজের নাম যোগ করতে লিখুন',
    phoneLabel: 'ফোন নম্বর',
    invalidPhone: 'সঠিক ফোন নম্বর দিন',
    invalidPostalCode: 'সঠিক পোস্ট কোড দিন',
    currencyTitle: 'মুদ্রা',
    timezoneTitle: 'সময় অঞ্চল',
    countryCode: 'দেশের কোড',
  ),
  'zh': CscLabels(
    countryLabel: '国家/地区',
    stateLabel: '省/州',
    cityLabel: '城市',
    countryHint: '选择国家/地区',
    stateHint: '选择省/州',
    cityHint: '选择城市',
    searchHint: '搜索...',
    noResults: '未找到结果',
    close: '关闭',
    useCustom: '使用“{value}”',
    selectCountryFirst: '请先选择国家/地区',
    selectStateFirst: '请先选择省/州',
    loading: '加载中...',
    clear: '清除',
    typeToAdd: '输入以添加自定义项',
    phoneLabel: '电话号码',
    invalidPhone: '请输入有效的电话号码',
    invalidPostalCode: '请输入有效的邮政编码',
    currencyTitle: '货币',
    timezoneTitle: '时区',
    countryCode: '国家/地区代码',
  ),
  'ja': CscLabels(
    countryLabel: '国',
    stateLabel: '都道府県/州',
    cityLabel: '市区町村',
    countryHint: '国を選択',
    stateHint: '都道府県/州を選択',
    cityHint: '市区町村を選択',
    searchHint: '検索...',
    noResults: '結果が見つかりません',
    close: '閉じる',
    useCustom: '「{value}」を使用',
    selectCountryFirst: '先に国を選択してください',
    selectStateFirst: '先に都道府県/州を選択してください',
    loading: '読み込み中...',
    clear: 'クリア',
    typeToAdd: '入力して追加',
    phoneLabel: '電話番号',
    invalidPhone: '有効な電話番号を入力してください',
    invalidPostalCode: '有効な郵便番号を入力してください',
    currencyTitle: '通貨',
    timezoneTitle: 'タイムゾーン',
    countryCode: '国番号',
  ),
  'ru': CscLabels(
    countryLabel: 'Страна',
    stateLabel: 'Регион',
    cityLabel: 'Город',
    countryHint: 'Выберите страну',
    stateHint: 'Выберите регион',
    cityHint: 'Выберите город',
    searchHint: 'Поиск...',
    noResults: 'Ничего не найдено',
    close: 'Закрыть',
    useCustom: 'Использовать «{value}»',
    selectCountryFirst: 'Сначала выберите страну',
    selectStateFirst: 'Сначала выберите регион',
    loading: 'Загрузка...',
    clear: 'Очистить',
    typeToAdd: 'Введите, чтобы добавить свой вариант',
    phoneLabel: 'Номер телефона',
    invalidPhone: 'Введите корректный номер телефона',
    invalidPostalCode: 'Введите корректный почтовый индекс',
    currencyTitle: 'Валюта',
    timezoneTitle: 'Часовой пояс',
    countryCode: 'Код страны',
  ),
  'tr': CscLabels(
    countryLabel: 'Ülke',
    stateLabel: 'Bölge',
    cityLabel: 'Şehir',
    countryHint: 'Ülke seçin',
    stateHint: 'Bölge seçin',
    cityHint: 'Şehir seçin',
    searchHint: 'Ara...',
    noResults: 'Sonuç bulunamadı',
    close: 'Kapat',
    useCustom: '"{value}" kullan',
    selectCountryFirst: 'Önce bir ülke seçin',
    selectStateFirst: 'Önce bir bölge seçin',
    loading: 'Yükleniyor...',
    clear: 'Temizle',
    typeToAdd: 'Kendi değerinizi eklemek için yazın',
    phoneLabel: 'Telefon numarası',
    invalidPhone: 'Geçerli bir telefon numarası girin',
    invalidPostalCode: 'Geçerli bir posta kodu girin',
    currencyTitle: 'Para birimi',
    timezoneTitle: 'Saat dilimi',
    countryCode: 'Ülke kodu',
  ),
};
