import 'package:material_ui/material_ui.dart';

import '../data/search.dart';
import 'csc_labels.dart';
import 'csc_picker_style.dart';

/// One entry of a selection list.
@immutable
class CscOption<T> {
  /// Creates an entry showing [label] for [value].
  const CscOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.leading,
    this.searchTerms = const [],
  });

  /// The value returned when this entry is chosen.
  final T value;

  /// Main text of the entry; also what search matches against.
  final String label;

  /// Optional second line.
  final String? subtitle;

  /// Optional leading widget, for example a flag.
  final Widget? leading;

  /// Extra strings the search also matches (codes, other names, ...).
  final List<String> searchTerms;
}

/// Builds a custom entry widget. [selected] is true for the current value.
typedef CscItemBuilder<T> = Widget Function(
  BuildContext context,
  CscOption<T> option,
  bool selected,
);

/// Opens a searchable list of [options] and returns the chosen value, or
/// `null` when the user closes it.
///
/// When [customValue] is given, typing text that matches no entry offers a
/// "use what I typed" entry whose value is `customValue(text)`.
Future<T?> showCscSelection<T>({
  required BuildContext context,
  required String title,
  required List<CscOption<T>> options,
  T? selected,
  List<CscOption<T>> pinned = const [],
  CscPickerMode mode = CscPickerMode.bottomSheet,
  CscPickerStyle style = const CscPickerStyle(),
  CscLabels labels = const CscLabels(),
  T Function(String text)? customValue,
  CscItemBuilder<T>? itemBuilder,
}) {
  Widget sheet(
    BuildContext context, {
    bool bottomSheet = false,
    ScrollController? scrollController,
  }) => CscSelectionSheet<T>(
    title: title,
    options: options,
    pinned: pinned,
    selected: selected,
    style: bottomSheet
        ? style.copyWith(
            borderRadius: BorderRadius.only(
              topLeft: style.borderRadius.topLeft,
              topRight: style.borderRadius.topRight,
            ),
          )
        : style,
    labels: labels,
    customValue: customValue,
    itemBuilder: itemBuilder,
    bottomSheetLayout: bottomSheet,
    scrollController: scrollController,
  );
  final barrier = style.barrierColor ?? Colors.black54;

  switch (mode) {
    case CscPickerMode.bottomSheet:
      return showModalBottomSheet<T>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        barrierColor: barrier,
        // Lifted above the keyboard; the fixed height is clamped to the
        // space left, so the search box and list stay visible while typing.
        builder: (context) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * style.heightFactor,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final height = constraints.maxHeight;
                // The list drives the sheet: once scrolled to the top,
                // dragging down shrinks the sheet, and letting go past
                // halfway (or flinging) snaps it to zero, which closes the
                // route. Dragging up scrolls the list again.
                return DraggableScrollableSheet(
                  initialChildSize: 1,
                  minChildSize: 0,
                  snap: true,
                  builder: (context, controller) => OverflowBox(
                    // Keeps the content at full height so it slides down
                    // with the sheet instead of being squeezed.
                    alignment: Alignment.topCenter,
                    minHeight: height,
                    maxHeight: height,
                    child: sheet(
                      context,
                      bottomSheet: true,
                      scrollController: controller,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
    case CscPickerMode.centerDialog:
      return showDialog<T>(
        context: context,
        barrierColor: barrier,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.all(24),
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * style.heightFactor,
            width: 480,
            child: sheet(context),
          ),
        ),
      );
    case CscPickerMode.dialog:
      return showGeneralDialog<T>(
        context: context,
        barrierLabel: title,
        barrierDismissible: true,
        barrierColor: barrier,
        transitionDuration: style.transitionDuration,
        // The panel shrinks above the keyboard instead of hiding behind it.
        pageBuilder: (context, _, _) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: style.margin,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 560,
                    maxHeight:
                        MediaQuery.sizeOf(context).height * style.heightFactor,
                  ),
                  child: sheet(context),
                ),
              ),
            ),
          ),
        ),
        transitionBuilder: (_, animation, _, child) => SlideTransition(
          position: Tween(
            begin: const Offset(0, -1),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(animation),
          child: child,
        ),
      );
  }
}

/// The searchable list shown by [showCscSelection]. Pops the route with the
/// chosen value.
class CscSelectionSheet<T> extends StatefulWidget {
  /// Creates the list.
  const CscSelectionSheet({
    super.key,
    required this.title,
    required this.options,
    this.pinned = const [],
    this.selected,
    this.style = const CscPickerStyle(),
    this.labels = const CscLabels(),
    this.customValue,
    this.itemBuilder,
    this.bottomSheetLayout = false,
    this.scrollController,
  });

  /// Title above the search box.
  final String title;

  /// Entries to choose from.
  final List<CscOption<T>> options;

  /// Entries shown first, above a divider, while the search box is empty.
  final List<CscOption<T>> pinned;

  /// The current value, highlighted in the list.
  final T? selected;

  /// Visual options.
  final CscPickerStyle style;

  /// Texts.
  final CscLabels labels;

  /// Turns typed text into a value; enables the "use what I typed" entry.
  final T Function(String text)? customValue;

  /// Replaces the default entry widget.
  final CscItemBuilder<T>? itemBuilder;

  /// Lays the list out as a bottom sheet: a drag handle and a left-aligned
  /// title on top, room for the system inset (home indicator) at the bottom,
  /// and no close button unless [CscPickerStyle.showCloseButton] is `true`.
  final bool bottomSheetLayout;

  /// Controller for the list, for example the one a
  /// [DraggableScrollableSheet] provides so that dragging the list down
  /// moves the sheet.
  final ScrollController? scrollController;

  @override
  State<CscSelectionSheet<T>> createState() => _CscSelectionSheetState<T>();
}

class _CscSelectionSheetState<T> extends State<CscSelectionSheet<T>> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  /// Folded label and search terms of each option, built once: a state can
  /// list ~2,000 cities and the filter runs on every keystroke.
  late List<String> _index;
  late List<String> _labels;
  late List<CscOption<T>> _filtered;
  bool _exactMatch = false;

  @override
  void initState() {
    super.initState();
    _buildIndex();
  }

  @override
  void didUpdateWidget(CscSelectionSheet<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.options, widget.options)) {
      _buildIndex();
      _filter(_search.text);
    }
  }

  void _buildIndex() {
    _labels = [for (final o in widget.options) foldForSearch(o.label)];
    _index = [
      for (var i = 0; i < widget.options.length; i++)
        [
          _labels[i],
          for (final t in widget.options[i].searchTerms) foldForSearch(t),
        ].join('\u0000'),
    ];
    _filtered = widget.options;
    _exactMatch = false;
  }

  void _filter(String text) {
    _query = foldForSearch(text);
    _exactMatch = false;
    if (_query.isEmpty) {
      _filtered = widget.options;
      return;
    }
    final words = _query.split(RegExp(r'\s+'));
    final options = widget.options;
    // Name matches first (those starting with the query on top), then
    // matches on extra terms such as codes or the parent region.
    final starts = <CscOption<T>>[];
    final names = <CscOption<T>>[];
    final terms = <CscOption<T>>[];
    for (var i = 0; i < options.length; i++) {
      if (!words.every(_index[i].contains)) continue;
      final label = _labels[i];
      if (label == _query) _exactMatch = true;
      if (label.startsWith(_query)) {
        starts.add(options[i]);
      } else if (words.every(label.contains)) {
        names.add(options[i]);
      } else {
        terms.add(options[i]);
      }
    }
    _filtered = [...starts, ...names, ...terms];
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = widget.style;
    final labels = widget.labels;
    final filtered = _filtered;
    // A bottom sheet reaches the screen edge: keep clear of the home
    // indicator, unless the keyboard already covers that area.
    final bottomInset =
        widget.bottomSheetLayout && MediaQuery.viewInsetsOf(context).bottom == 0
        ? MediaQuery.paddingOf(context).bottom
        : 0.0;
    final typed = _search.text.trim();
    final showCustom =
        widget.customValue != null && typed.isNotEmpty && !_exactMatch;
    final showPinned = _query.isEmpty && widget.pinned.isNotEmpty;
    final showClose = style.showCloseButton ?? !widget.bottomSheetLayout;

    // Rows are resolved by index, with no per-build list: a state can have
    // ~2,000 cities and the keyboard animation rebuilds every frame.
    final customCount = showCustom ? 1 : 0;
    final pinnedCount = showPinned ? widget.pinned.length + 1 : 0;
    final rowCount = customCount + pinnedCount + filtered.length;

    Widget buildRow(BuildContext context, int i) {
      if (i < customCount) {
        return _tile(
          context,
          CscOption<T>(
            value: widget.customValue!(typed),
            label: labels.useCustom.replaceAll('{value}', typed),
          ),
          false,
          icon: Icons.edit_location_alt_outlined,
        );
      }
      i -= customCount;
      if (i < pinnedCount) {
        if (i == widget.pinned.length) return const Divider(height: 1);
        final o = widget.pinned[i];
        return _tile(context, o, o.value == widget.selected);
      }
      final o = filtered[i - pinnedCount];
      return _tile(context, o, o.value == widget.selected);
    }

    const listPadding = EdgeInsets.symmetric(vertical: 8);
    final list = style.showDividers
        ? ListView.separated(
            controller: widget.scrollController,
            padding: listPadding,
            itemCount: rowCount,
            itemBuilder: buildRow,
            separatorBuilder: (_, _) => const Divider(height: 1),
          )
        : ListView.builder(
            controller: widget.scrollController,
            padding: listPadding,
            itemCount: rowCount,
            itemBuilder: buildRow,
          );

    return Material(
      color: style.backgroundColor ?? theme.colorScheme.surface,
      borderRadius: style.borderRadius,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          if (widget.bottomSheetLayout)
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 4),
              child: Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.4,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            )
          else
            const SizedBox(height: 14),
          Align(
            alignment: widget.bottomSheetLayout
                ? AlignmentDirectional.centerStart
                : AlignmentDirectional.center,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: widget.bottomSheetLayout ? style.itemPadding.left : 0,
                end: widget.bottomSheetLayout ? style.itemPadding.right : 0,
                top: widget.bottomSheetLayout ? 4 : 0,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  widget.title,
                  style:
                      style.titleStyle ??
                      (widget.bottomSheetLayout
                              ? theme.textTheme.titleLarge
                              : theme.textTheme.titleMedium)
                          ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: TextField(
              controller: _search,
              autofocus: false,
              textInputAction: TextInputAction.search,
              style: style.searchTextStyle,
              onChanged: (v) => setState(() => _filter(v)),
              decoration:
                  (style.searchDecoration ??
                          const InputDecoration(
                            isDense: true,
                            prefixIcon: Icon(Icons.search),
                            contentPadding: EdgeInsets.symmetric(vertical: 14),
                          ))
                      .copyWith(
                        hintText:
                            style.searchDecoration?.hintText ??
                            labels.searchHint,
                      ),
            ),
          ),
          Expanded(
            child: rowCount == 0
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        labels.noResults,
                        style:
                            style.subtitleTextStyle ??
                            theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ),
                  )
                : list,
          ),
          if (showClose)
            Padding(
              padding: EdgeInsets.only(bottom: 12 + bottomInset, top: 4),
              child: OutlinedButton(
                style:
                    style.closeButtonStyle ??
                    OutlinedButton.styleFrom(shape: const StadiumBorder()),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(labels.close),
              ),
            ),
          if (!showClose) SizedBox(height: bottomInset),
        ],
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    CscOption<T> option,
    bool selected, {
    IconData? icon,
  }) {
    final custom = widget.itemBuilder;
    if (custom != null && icon == null) {
      return InkWell(
        onTap: () => Navigator.of(context).pop(option.value),
        child: custom(context, option, selected),
      );
    }
    final theme = Theme.of(context);
    final style = widget.style;
    final base = style.itemTextStyle ?? theme.textTheme.bodyLarge;
    final textStyle = selected
        ? (style.selectedItemTextStyle ??
              base?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ))
        : base;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(option.value),
        child: Container(
          color: selected
              ? (style.selectedItemColor ??
                    theme.colorScheme.primary.withValues(alpha: 0.08))
              : null,
          padding: style.itemPadding,
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
              ] else if (option.leading != null) ...[
                option.leading!,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(option.label, style: textStyle),
                    if (option.subtitle != null && option.subtitle!.isNotEmpty)
                      Text(
                        option.subtitle!,
                        style:
                            style.subtitleTextStyle ??
                            theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                      ),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check, size: 20, color: theme.colorScheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
