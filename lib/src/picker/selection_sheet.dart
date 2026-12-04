import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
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
    this.group,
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

  /// Section this entry is listed under, for example the region of a
  /// province. When any entry has one, the list shows section headers (and
  /// shows the section under each match while searching).
  final String? group;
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
///
/// Arrow keys move a highlight through the entries and Enter picks the
/// highlighted one (while searching, the first match is highlighted, so
/// typing then pressing Enter picks it).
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

/// One row of the list.
sealed class _Row {
  const _Row();
}

final class _OptionRow<T> extends _Row {
  const _OptionRow(this.option, {this.custom = false});
  final CscOption<T> option;
  final bool custom;
}

final class _HeaderRow extends _Row {
  const _HeaderRow(this.text);
  final String text;
}

final class _DividerRow extends _Row {
  const _DividerRow();
}

class _CscSelectionSheetState<T> extends State<CscSelectionSheet<T>> {
  final TextEditingController _search = TextEditingController();
  final GlobalKey _highlightKey = GlobalKey();
  ScrollController? _ownScroll;
  String _query = '';

  /// Folded label and search terms of each option, built once: a state can
  /// list ~2,000 cities and the filter runs on every keystroke.
  late List<String> _index;
  late List<String> _labels;

  /// The options with section headers, for the empty search; `null` when no
  /// option has a group.
  List<_Row>? _grouped;
  late List<CscOption<T>> _filtered;
  bool _exactMatch = false;

  /// What the list shows, rebuilt when the search changes (not per frame:
  /// the keyboard animation rebuilds the sheet every frame).
  List<_Row> _rows = const [];

  /// Index into [_rows] of the highlighted entry.
  int? _highlight;

  ScrollController get _scroll =>
      widget.scrollController ?? (_ownScroll ??= ScrollController());

  bool get _hasGroups => _grouped != null;

  @override
  void initState() {
    super.initState();
    _buildIndex();
    _rebuildRows();
  }

  @override
  void didUpdateWidget(CscSelectionSheet<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.options, widget.options)) {
      _buildIndex();
      _filter(_search.text);
    }
    if (!identical(oldWidget.options, widget.options) ||
        !identical(oldWidget.pinned, widget.pinned) ||
        oldWidget.labels != widget.labels) {
      _rebuildRows();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _ownScroll?.dispose();
    super.dispose();
  }

  void _buildIndex() {
    final options = widget.options;
    _labels = [for (final o in options) foldForSearch(o.label)];
    _index = [
      for (var i = 0; i < options.length; i++)
        [
          _labels[i],
          for (final t in options[i].searchTerms) foldForSearch(t),
          if (options[i].group case final g?) foldForSearch(g),
        ].join('\u0000'),
    ];
    _filtered = options;
    _exactMatch = false;

    _grouped = null;
    if (options.any((o) => o.group != null)) {
      final ungrouped = <_Row>[];
      final groups = <String, List<_Row>>{};
      for (final o in options) {
        final g = o.group;
        if (g == null) {
          ungrouped.add(_OptionRow<T>(o));
        } else {
          groups.putIfAbsent(g, () => []).add(_OptionRow<T>(o));
        }
      }
      final names = groups.keys.toList()
        ..sort((a, b) => foldForSearch(a).compareTo(foldForSearch(b)));
      _grouped = [
        ...ungrouped,
        for (final name in names) ...[_HeaderRow(name), ...groups[name]!],
      ];
    }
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

  void _rebuildRows() {
    final typed = _search.text.trim();
    final rows = <_Row>[
      if (widget.customValue != null && typed.isNotEmpty && !_exactMatch)
        _OptionRow<T>(
          CscOption<T>(
            value: widget.customValue!(typed),
            label: widget.labels.useCustom.replaceAll('{value}', typed),
          ),
          custom: true,
        ),
      if (_query.isEmpty && widget.pinned.isNotEmpty) ...[
        for (final o in widget.pinned) _OptionRow<T>(o),
        const _DividerRow(),
      ],
      if (_query.isEmpty && _grouped != null)
        ..._grouped!
      else
        for (final o in _filtered) _OptionRow<T>(o),
    ];
    _rows = rows;
    // While searching, highlight the first real match (or the typed-in
    // entry when nothing matches), so Enter picks what is on top.
    _highlight = null;
    if (_query.isNotEmpty) {
      for (var i = 0; i < rows.length; i++) {
        final row = rows[i];
        if (row is _OptionRow<T> && !row.custom) {
          _highlight = i;
          break;
        }
      }
      if (_highlight == null && rows.isNotEmpty && rows.first is _OptionRow) {
        _highlight = 0;
      }
    }
  }

  void _onSearchChanged(String text) {
    setState(() {
      _filter(text);
      _rebuildRows();
    });
    if (_scroll.hasClients && _scroll.offset != 0) _scroll.jumpTo(0);
  }

  void _clearSearch() {
    _search.clear();
    _onSearchChanged('');
  }

  void _pick(_OptionRow<T> row) => Navigator.of(context).pop(row.option.value);

  void _pickHighlighted() {
    final i = _highlight;
    if (i == null || i >= _rows.length) return;
    final row = _rows[i];
    if (row is _OptionRow<T>) _pick(row);
  }

  void _moveHighlight(int delta) {
    final selectable = [
      for (var i = 0; i < _rows.length; i++)
        if (_rows[i] is _OptionRow) i,
    ];
    if (selectable.isEmpty) return;
    final current = _highlight == null ? -1 : selectable.indexOf(_highlight!);
    final next = current < 0
        ? (delta > 0 ? 0 : selectable.length - 1)
        : (current + delta).clamp(0, selectable.length - 1);
    setState(() => _highlight = selectable[next]);
    _revealHighlight(delta > 0);
  }

  /// Scrolls the highlighted row into view. A row far off screen is not
  /// built yet, so jump near it by the average row height first.
  void _revealHighlight(bool down) {
    final index = _highlight;
    if (index == null) return;
    final policy = down
        ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
        : ScrollPositionAlignmentPolicy.keepVisibleAtStart;
    bool reveal() {
      final context = _highlightKey.currentContext;
      if (context == null) return false;
      Scrollable.ensureVisible(context, alignmentPolicy: policy);
      return true;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || reveal() || !_scroll.hasClients) return;
      final position = _scroll.position;
      final average =
          (position.maxScrollExtent + position.viewportDimension) /
          _rows.length;
      _scroll.jumpTo(
        (average * index - position.viewportDimension / 2).clamp(
          0,
          position.maxScrollExtent,
        ),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) reveal();
      });
    });
  }

  static bool get _isDesktop => switch (defaultTargetPlatform) {
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = widget.style;
    final labels = widget.labels;
    final rows = _rows;
    final sheet = widget.bottomSheetLayout;
    // A bottom sheet reaches the screen edge: keep clear of the home
    // indicator, unless the keyboard already covers that area.
    final bottomInset = sheet && MediaQuery.viewInsetsOf(context).bottom == 0
        ? MediaQuery.paddingOf(context).bottom
        : 0.0;
    final showClose = style.showCloseButton ?? !sheet;

    Widget buildRow(BuildContext context, int i) => switch (rows[i]) {
      _OptionRow<T>(:final option, :final custom) => KeyedSubtree(
        key: i == _highlight ? _highlightKey : null,
        child: _tile(
          context,
          rows[i] as _OptionRow<T>,
          selected: !custom && option.value == widget.selected,
          highlighted: i == _highlight,
        ),
      ),
      _HeaderRow(:final text) => _header(context, text),
      _DividerRow() => const Divider(height: 1),
      _ => const SizedBox.shrink(),
    };

    final list = style.showDividers
        ? ListView.separated(
            controller: _scroll,
            padding: style.listPadding,
            itemCount: rows.length,
            itemBuilder: buildRow,
            separatorBuilder: (_, i) =>
                rows[i] is _OptionRow && rows[i + 1] is _OptionRow
                ? const Divider(height: 1)
                : const SizedBox.shrink(),
          )
        : ListView.builder(
            controller: _scroll,
            padding: style.listPadding,
            itemCount: rows.length,
            itemBuilder: buildRow,
          );

    final title = Padding(
      padding: sheet
          ? EdgeInsetsDirectional.fromSTEB(
              style.itemPadding.left,
              style.showDragHandle ? 4 : 16,
              style.itemPadding.right,
              0,
            )
          : const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Semantics(
        header: true,
        child: Text(
          widget.title,
          textAlign: sheet ? TextAlign.start : TextAlign.center,
          style:
              style.titleStyle ??
              (sheet ? theme.textTheme.titleLarge : theme.textTheme.titleMedium)
                  ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );

    return Material(
      color: style.backgroundColor ?? theme.colorScheme.surface,
      borderRadius: style.borderRadius,
      clipBehavior: Clip.antiAlias,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
              _moveHighlight(1),
          const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
              _moveHighlight(-1),
          const SingleActivator(LogicalKeyboardKey.pageDown): () =>
              _moveHighlight(10),
          const SingleActivator(LogicalKeyboardKey.pageUp): () =>
              _moveHighlight(-10),
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (sheet && style.showDragHandle)
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 6),
                  width: 32,
                  height: 4,
                  decoration: BoxDecoration(
                    color:
                        style.dragHandleColor ??
                        theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.4,
                        ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            title,
            Padding(padding: style.searchPadding, child: _searchField(context)),
            Expanded(child: rows.isEmpty ? _empty(context) : list),
            if (showClose)
              Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 12 + bottomInset, top: 4),
                  child: OutlinedButton(
                    style:
                        style.closeButtonStyle ??
                        OutlinedButton.styleFrom(shape: const StadiumBorder()),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(labels.close),
                  ),
                ),
              )
            else
              SizedBox(height: bottomInset),
          ],
        ),
      ),
    );
  }

  Widget _searchField(BuildContext context) {
    final theme = Theme.of(context);
    final style = widget.style;
    final custom = style.searchDecoration;
    final clear = _search.text.isEmpty
        ? null
        : IconButton(
            tooltip: widget.labels.clear,
            icon: const Icon(Icons.close, size: 20),
            onPressed: _clearSearch,
          );
    final decoration =
        (custom ??
                InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerHighest,
                  prefixIcon: const Icon(Icons.search),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide.none,
                  ),
                ))
            .copyWith(
              hintText: custom?.hintText ?? widget.labels.searchHint,
              suffixIcon: custom?.suffixIcon ?? clear,
            );
    return TextField(
      controller: _search,
      autofocus: style.autofocusSearch ?? _isDesktop,
      textInputAction: TextInputAction.search,
      style: style.searchTextStyle,
      onChanged: _onSearchChanged,
      onSubmitted: (_) => _pickHighlighted(),
      decoration: decoration,
    );
  }

  Widget _empty(BuildContext context) {
    final theme = Theme.of(context);
    final addOwn =
        widget.customValue != null &&
        _search.text.trim().isEmpty &&
        widget.options.isEmpty;
    final color = theme.colorScheme.onSurfaceVariant;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              addOwn ? Icons.edit_outlined : Icons.search_off,
              size: 40,
              color: color.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 12),
            Text(
              addOwn ? widget.labels.typeToAdd : widget.labels.noResults,
              textAlign: TextAlign.center,
              style:
                  widget.style.subtitleTextStyle ??
                  theme.textTheme.bodyMedium?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, String text) {
    final theme = Theme.of(context);
    final padding = widget.style.itemPadding;
    return Semantics(
      header: true,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          padding.left,
          16,
          padding.right,
          6,
        ),
        child: Text(
          text,
          style:
              widget.style.sectionHeaderStyle ??
              theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    _OptionRow<T> row, {
    required bool selected,
    required bool highlighted,
  }) {
    final option = row.option;
    final theme = Theme.of(context);
    final style = widget.style;
    final background = selected
        ? (style.selectedItemColor ??
              theme.colorScheme.primary.withValues(alpha: 0.08))
        : highlighted
        ? (style.highlightColor ??
              theme.colorScheme.onSurface.withValues(alpha: 0.08))
        : null;
    final custom = widget.itemBuilder;
    if (custom != null && !row.custom) {
      return Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: background ?? Colors.transparent,
          child: InkWell(
            onTap: () => _pick(row),
            child: custom(context, option, selected),
          ),
        ),
      );
    }
    final base = style.itemTextStyle ?? theme.textTheme.bodyLarge;
    final textStyle = selected
        ? (style.selectedItemTextStyle ??
              base?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ))
        : base;
    // While searching a grouped list, show each match's section.
    final subtitle =
        option.subtitle ??
        (_query.isNotEmpty && _hasGroups ? option.group : null);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: background ?? Colors.transparent,
        child: InkWell(
          onTap: () => _pick(row),
          child: Padding(
            padding: style.itemPadding,
            child: Row(
              children: [
                if (row.custom) ...[
                  Icon(
                    Icons.edit_location_alt_outlined,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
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
                      if (subtitle != null && subtitle.isNotEmpty)
                        Text(
                          subtitle,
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
      ),
    );
  }
}
