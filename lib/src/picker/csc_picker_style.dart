import 'package:material_ui/material_ui.dart';

/// How the list of choices opens.
enum CscPickerMode {
  /// A modal bottom sheet with a drag handle (the default). Dragging the
  /// list down once it is scrolled to the top closes it.
  bottomSheet,

  /// A rounded panel that slides down from the top (the look of 0.0.x).
  dialog,

  /// A centered Material dialog.
  centerDialog,
}

/// Visual options of the selection list (dialog or bottom sheet).
///
/// Anything left `null` follows the app's [Theme], so the picker looks right
/// in light and dark mode without configuration.
@immutable
class CscPickerStyle {
  /// Creates a style; every value is optional.
  const CscPickerStyle({
    this.backgroundColor,
    this.barrierColor,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.heightFactor = 0.7,
    this.margin = const EdgeInsets.only(top: 60, left: 12, right: 12),
    this.titleStyle,
    this.itemTextStyle,
    this.selectedItemTextStyle,
    this.subtitleTextStyle,
    this.searchTextStyle,
    this.searchDecoration,
    this.itemPadding = const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    this.selectedItemColor,
    this.showDividers = false,
    this.closeButtonStyle,
    this.showCloseButton,
    this.transitionDuration = const Duration(milliseconds: 300),
    this.showDragHandle = true,
    this.dragHandleColor,
    this.highlightColor,
    this.sectionHeaderStyle,
    this.searchPadding = const EdgeInsets.fromLTRB(16, 8, 16, 8),
    this.listPadding = const EdgeInsets.only(bottom: 8),
    this.autofocusSearch,
  });

  /// Background of the list panel. Defaults to the theme's surface color.
  final Color? backgroundColor;

  /// Color behind the panel. Defaults to 50 % black.
  final Color? barrierColor;

  /// Corner radius of the panel. A bottom sheet uses only the top corners.
  final BorderRadius borderRadius;

  /// Height of the panel as a fraction of the screen height.
  final double heightFactor;

  /// Space around the panel in [CscPickerMode.dialog].
  final EdgeInsets margin;

  /// Style of the list title.
  final TextStyle? titleStyle;

  /// Style of each entry.
  final TextStyle? itemTextStyle;

  /// Style of the currently selected entry. Defaults to [itemTextStyle] in
  /// bold primary color.
  final TextStyle? selectedItemTextStyle;

  /// Style of the second line of an entry (phone code, state type, ...).
  final TextStyle? subtitleTextStyle;

  /// Style of the text typed into the search box.
  final TextStyle? searchTextStyle;

  /// Decoration of the search box. Defaults to a filled, rounded field with
  /// a search icon and a clear button; `hintText` defaults to
  /// [CscLabels.searchHint] and the clear button is added unless the
  /// decoration sets a `suffixIcon`.
  final InputDecoration? searchDecoration;

  /// Padding of each entry.
  final EdgeInsets itemPadding;

  /// Background of the currently selected entry.
  final Color? selectedItemColor;

  /// Whether to draw a divider between entries.
  final bool showDividers;

  /// Style of the close button.
  final ButtonStyle? closeButtonStyle;

  /// Whether to show the close button under the list.
  ///
  /// When `null` (the default) the dialogs show it and the bottom sheet does
  /// not: the sheet closes by dragging it down (from the handle, or from the
  /// list once it is scrolled to the top), tapping outside it, or going
  /// back.
  final bool? showCloseButton;

  /// Duration of the open and close animation.
  final Duration transitionDuration;

  /// Whether the bottom sheet shows a drag handle above the title.
  final bool showDragHandle;

  /// Color of the drag handle. Defaults to the theme's outline color.
  final Color? dragHandleColor;

  /// Background of the entry highlighted with the arrow keys (and of the
  /// first match while searching, which Enter picks).
  final Color? highlightColor;

  /// Style of the section headers shown when entries are grouped, for
  /// example states under their region.
  final TextStyle? sectionHeaderStyle;

  /// Space around the search box.
  final EdgeInsets searchPadding;

  /// Space around the list of entries.
  final EdgeInsets listPadding;

  /// Whether the search box takes focus when the list opens. When `null`
  /// (the default) it does on desktop platforms, where typing right away is
  /// expected, and not on phones and tablets, where the keyboard would cover
  /// half the list.
  final bool? autofocusSearch;

  /// Returns a copy with the given values replaced.
  CscPickerStyle copyWith({
    Color? backgroundColor,
    Color? barrierColor,
    BorderRadius? borderRadius,
    double? heightFactor,
    EdgeInsets? margin,
    TextStyle? titleStyle,
    TextStyle? itemTextStyle,
    TextStyle? selectedItemTextStyle,
    TextStyle? subtitleTextStyle,
    TextStyle? searchTextStyle,
    InputDecoration? searchDecoration,
    EdgeInsets? itemPadding,
    Color? selectedItemColor,
    bool? showDividers,
    ButtonStyle? closeButtonStyle,
    bool? showCloseButton,
    Duration? transitionDuration,
    bool? showDragHandle,
    Color? dragHandleColor,
    Color? highlightColor,
    TextStyle? sectionHeaderStyle,
    EdgeInsets? searchPadding,
    EdgeInsets? listPadding,
    bool? autofocusSearch,
  }) => CscPickerStyle(
    backgroundColor: backgroundColor ?? this.backgroundColor,
    barrierColor: barrierColor ?? this.barrierColor,
    borderRadius: borderRadius ?? this.borderRadius,
    heightFactor: heightFactor ?? this.heightFactor,
    margin: margin ?? this.margin,
    titleStyle: titleStyle ?? this.titleStyle,
    itemTextStyle: itemTextStyle ?? this.itemTextStyle,
    selectedItemTextStyle: selectedItemTextStyle ?? this.selectedItemTextStyle,
    subtitleTextStyle: subtitleTextStyle ?? this.subtitleTextStyle,
    searchTextStyle: searchTextStyle ?? this.searchTextStyle,
    searchDecoration: searchDecoration ?? this.searchDecoration,
    itemPadding: itemPadding ?? this.itemPadding,
    selectedItemColor: selectedItemColor ?? this.selectedItemColor,
    showDividers: showDividers ?? this.showDividers,
    closeButtonStyle: closeButtonStyle ?? this.closeButtonStyle,
    showCloseButton: showCloseButton ?? this.showCloseButton,
    transitionDuration: transitionDuration ?? this.transitionDuration,
    showDragHandle: showDragHandle ?? this.showDragHandle,
    dragHandleColor: dragHandleColor ?? this.dragHandleColor,
    highlightColor: highlightColor ?? this.highlightColor,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    searchPadding: searchPadding ?? this.searchPadding,
    listPadding: listPadding ?? this.listPadding,
    autofocusSearch: autofocusSearch ?? this.autofocusSearch,
  );
}
