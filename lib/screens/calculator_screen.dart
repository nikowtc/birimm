import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../logic/row_calculator.dart';
import '../models/calculation_row.dart';
import '../models/currency.dart';
import '../models/currency_catalog.dart';
import '../providers/calculator_controller.dart';
import '../theme/app_theme.dart';
import '../utils/error_messages.dart';
import '../utils/formatting.dart';
import '../widgets/currency_picker_dialog.dart';
import '../widgets/motion.dart';
import '../widgets/panel.dart';
import 'quick_conversion_panel.dart';

enum CalculatorMode { quick, advanced }

/// Slim two-position mode switcher (`Quick | Advanced`) with a smooth sliding
/// pill indicator shared by the mobile top bar and desktop calculator header.
class CalculatorModeSwitch extends StatelessWidget {
  const CalculatorModeSwitch({
    super.key,
    required this.mode,
    required this.onChanged,
    this.compact = false,
  });

  final CalculatorMode mode;
  final ValueChanged<CalculatorMode> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final totalWidth = compact ? 152.0 : 186.0;
    final height = compact ? 30.0 : 34.0;

    return Container(
      key: const Key('calculator-mode-control'),
      width: totalWidth,
      height: height,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: colors.border),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: AppMotion.of(
                context,
                const Duration(milliseconds: 280),
              ),
              curve: AppMotion.curve,
              alignment: mode == CalculatorMode.quick
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.5,
                heightFactor: 1,
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceRaised,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: colors.borderStrong.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _ModeSwitchItem(
                  label: l10n.quickTab,
                  selected: mode == CalculatorMode.quick,
                  compact: compact,
                  onTap: () => onChanged(CalculatorMode.quick),
                ),
              ),
              Expanded(
                child: _ModeSwitchItem(
                  label: l10n.advancedTab,
                  selected: mode == CalculatorMode.advanced,
                  compact: compact,
                  onTap: () => onChanged(CalculatorMode.advanced),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModeSwitchItem extends StatefulWidget {
  const _ModeSwitchItem({
    required this.label,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  State<_ModeSwitchItem> createState() => _ModeSwitchItemState();
}

class _ModeSwitchItemState extends State<_ModeSwitchItem> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduced = AppMotion.isReduced(context);
    final duration = AppMotion.of(context, AppMotion.fast);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _pressed && !reduced ? 0.95 : 1.0,
        duration: AppMotion.of(context, const Duration(milliseconds: 180)),
        curve: AppMotion.curve,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(7),
          child: InkWell(
            onTap: widget.onTap,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            borderRadius: BorderRadius.circular(7),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedDefaultTextStyle(
                    duration: duration,
                    curve: AppMotion.curve,
                    style:
                        Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: widget.selected
                              ? colors.textPrimary
                              : _hovered
                              ? colors.textSecondary
                              : colors.textMuted,
                          fontSize: widget.compact ? 11.5 : 12.5,
                          fontWeight: widget.selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          letterSpacing: 0.2,
                        ) ??
                        TextStyle(
                          color: widget.selected
                              ? colors.textPrimary
                              : colors.textMuted,
                        ),
                    child: Text(widget.label, maxLines: 1),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The calculator-first surface: 3-row Quick Conversion as the primary entry
/// point, with the full multi-row Advanced calculator one tap away.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({
    super.key,
    this.mode = CalculatorMode.quick,
    this.onModeChanged,
  });

  final CalculatorMode mode;
  final ValueChanged<CalculatorMode>? onModeChanged;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _saving = false;
  late CalculatorMode _localMode = widget.mode;

  CalculatorMode get _effectiveMode =>
      widget.onModeChanged != null ? widget.mode : _localMode;

  void _setMode(CalculatorMode mode) {
    if (mode == _effectiveMode) return;
    if (widget.onModeChanged != null) {
      widget.onModeChanged!(mode);
    } else {
      setState(() => _localMode = mode);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _pickRowCurrency(CalculationRow row) async {
    final controller = context.read<CalculatorController>();
    final selected = await showCurrencyPicker(
      context,
      currencies: controller.currencies,
      selected: row.currency,
      title: context.l10n.selectCurrency,
      favoriteCodes: [
        for (final currency in controller.favoriteCurrencies) currency.code,
      ],
      onFavoriteToggle: controller.toggleCurrencyFavorite,
    );
    if (!mounted || selected == null) return;
    controller.setRowCurrency(row.id, selected);
  }

  Future<void> _pickOutputCurrency() async {
    final controller = context.read<CalculatorController>();
    final selected = await showCurrencyPicker(
      context,
      currencies: controller.currencies,
      selected: controller.outputCurrency,
      title: context.l10n.selectOutputCurrency,
      favoriteCodes: [
        for (final currency in controller.favoriteCurrencies) currency.code,
      ],
      onFavoriteToggle: controller.toggleCurrencyFavorite,
    );
    if (!mounted || selected == null) return;
    controller.setOutputCurrency(selected);
  }

  void _addRow() {
    final controller = context.read<CalculatorController>();
    controller.addRow();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: AppMotion.of(context, const Duration(milliseconds: 300)),
        curve: AppMotion.curve,
      );
    });
  }

  Future<void> _clearRows() async {
    final controller = context.read<CalculatorController>();
    final l10n = context.l10n;
    final hasInput = controller.rows.any((row) => row.hasInput);
    if (hasInput) {
      final confirmed = await showSmoothDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.clearRowsTitle),
          content: Text(l10n.clearRowsBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const Key('confirm-clear-rows'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.clearRows),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    controller.resetRows();
  }

  Future<void> _saveToHistory() async {
    final controller = context.read<CalculatorController>();
    final l10n = context.l10n;
    if (!controller.canSaveCalculation || _saving) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.nothingToSave)));
      return;
    }
    setState(() => _saving = true);
    final saved = await controller.saveCurrentCalculationToHistory();
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved ? l10n.calculationSaved : l10n.calculationSaveFailed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CalculatorController>();
    final l10n = context.l10n;
    final colors = context.colors;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 960;
    final reduced = AppMotion.isReduced(context);
    final mode = _effectiveMode;
    final switchDuration = AppMotion.of(
      context,
      const Duration(milliseconds: 320),
    );

    Widget buildAdvancedView() {
      final result = controller.calculation;
      final horizontalPadding = width >= 760 ? 28.0 : 16.0;
      final error = controller.rateRefreshError;
      final persistenceError = controller.persistenceError;
      final updatedText = controller.isLoadingRates
          ? l10n.updating
          : controller.ratesFetchedAt == null
          ? l10n.noRateSnapshot
          : formatTimestamp(
              controller.ratesFetchedAt,
              localeName: l10n.localeName,
            );

      final inputPanel = _InputPanel(
        controller: controller,
        result: result,
        onPickCurrency: _pickRowCurrency,
        onAddRow: _addRow,
        onClearRows: _clearRows,
      );
      final resultPanel = _ResultPanel(
        controller: controller,
        result: result,
        saving: _saving,
        onPickOutput: _pickOutputCurrency,
        onSave: _saveToHistory,
      );

      final advancedBody = LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 940) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: inputPanel),
                const SizedBox(width: 20),
                SizedBox(width: 360, child: resultPanel),
              ],
            );
          }
          // On mobile / narrow screens, place the Result card directly above
          // the inputs so the live total is immediately visible at the top.
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [resultPanel, const SizedBox(height: 16), inputPanel],
          );
        },
      );

      return SingleChildScrollView(
        key: const Key('calculator-page'),
        controller: _scrollController,
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          12,
          horizontalPadding,
          28,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Tooltip(
                    message: controller.isLoadingRates
                        ? l10n.updating
                        : l10n.refreshAll,
                    child: InteractiveSurface(
                      inkKey: const Key('refresh-rates-button'),
                      onTap: controller.isLoadingRates
                          ? null
                          : controller.refreshAllData,
                      borderRadius: BorderRadius.circular(8),
                      hoverColor: colors.surfaceMuted,
                      pressScale: 0.95,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedSwitcher(
                            duration: AppMotion.of(context, AppMotion.fast),
                            child: controller.isLoadingRates
                                ? SizedBox(
                                    key: const ValueKey('loading'),
                                    width: 12,
                                    height: 12,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 1.6,
                                      color: colors.accent,
                                    ),
                                  )
                                : Icon(
                                    Icons.refresh_rounded,
                                    key: const ValueKey('idle'),
                                    size: 14,
                                    color: colors.textMuted,
                                  ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            updatedText,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: colors.textMuted,
                                  fontSize: 11.5,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                AnimatedBannerSlot(
                  visible: error != null,
                  padding: const EdgeInsets.only(top: 8),
                  child: error == null
                      ? const SizedBox.shrink()
                      : NoticeBanner(
                          icon: Icons.error_outline_rounded,
                          tone: NoticeTone.danger,
                          message: localizePersistenceMessage(l10n, error),
                        ),
                ),
                AnimatedBannerSlot(
                  visible: persistenceError != null,
                  padding: const EdgeInsets.only(top: 8),
                  child: persistenceError == null
                      ? const SizedBox.shrink()
                      : NoticeBanner(
                          icon: Icons.save_outlined,
                          tone: NoticeTone.warning,
                          message: localizePersistenceMessage(
                            l10n,
                            persistenceError,
                          ),
                        ),
                ),
                const SizedBox(height: 10),
                advancedBody,
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isDesktop)
          Container(
            key: const Key('desktop-calculator-bar'),
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(bottom: BorderSide(color: colors.border)),
            ),
            child: Row(
              children: [CalculatorModeSwitch(mode: mode, onChanged: _setMode)],
            ),
          ),
        Expanded(
          child: _ModeFadeThrough(
            mode: mode,
            duration: switchDuration,
            reduced: reduced,
            quickChild: const QuickConversionPanel(key: Key('calculator-page')),
            advancedChild: buildAdvancedView(),
          ),
        ),
      ],
    );
  }
}

/// Non-overlapping fade-through transition between Quick and Advanced modes.
///
/// The outgoing mode fades out across the first 35% of the timeline; the
/// incoming mode starts only after the outgoing view is completely transparent
/// (35–100%), preventing dense UI double-exposure ghosting.
class _ModeFadeThrough extends StatefulWidget {
  const _ModeFadeThrough({
    required this.mode,
    required this.duration,
    required this.reduced,
    required this.quickChild,
    required this.advancedChild,
  });

  final CalculatorMode mode;
  final Duration duration;
  final bool reduced;
  final Widget quickChild;
  final Widget advancedChild;

  @override
  State<_ModeFadeThrough> createState() => _ModeFadeThroughState();
}

class _ModeFadeThroughState extends State<_ModeFadeThrough>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _exitOpacity;
  late final Animation<double> _enterOpacity;
  late final Animation<double> _enterScale;
  CalculatorMode? _outgoingMode;
  int _direction = 1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: 1,
    );
    _exitOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.35, curve: Curves.easeInCubic),
      ),
    );
    _enterOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 1.0, curve: AppMotion.curve),
      ),
    );
    _enterScale = Tween<double>(begin: 0.988, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 1.0, curve: AppMotion.curve),
      ),
    );
    _controller.addStatusListener(_handleStatus);
  }

  void _handleStatus(AnimationStatus status) {
    if (!mounted) return;
    if (status == AnimationStatus.completed && _outgoingMode != null) {
      setState(() => _outgoingMode = null);
    }
  }

  @override
  void didUpdateWidget(_ModeFadeThrough oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mode != widget.mode) {
      _direction = widget.mode == CalculatorMode.advanced ? 1 : -1;
      _outgoingMode = oldWidget.mode;
      _controller.duration = widget.duration;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_handleStatus)
      ..dispose();
    super.dispose();
  }

  Widget _childFor(CalculatorMode mode) {
    return mode == CalculatorMode.quick
        ? widget.quickChild
        : widget.advancedChild;
  }

  @override
  Widget build(BuildContext context) {
    final animating = _controller.isAnimating && _outgoingMode != null;
    final reduced = widget.reduced;

    final enterSlide = animating && !reduced
        ? Tween<Offset>(
            begin: Offset(0.045 * _direction, 0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: _controller,
              curve: const Interval(0.35, 1.0, curve: AppMotion.curve),
            ),
          )
        : const AlwaysStoppedAnimation<Offset>(Offset.zero);

    final exitSlide = animating && !reduced
        ? Tween<Offset>(
            begin: Offset.zero,
            end: Offset(-0.02 * _direction, 0),
          ).animate(
            CurvedAnimation(
              parent: _controller,
              curve: const Interval(0.0, 0.35, curve: Curves.easeInCubic),
            ),
          )
        : const AlwaysStoppedAnimation<Offset>(Offset.zero);

    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (animating)
            IgnorePointer(
              child: FadeTransition(
                opacity: _exitOpacity,
                child: SlideTransition(
                  position: exitSlide,
                  child: RepaintBoundary(child: _childFor(_outgoingMode!)),
                ),
              ),
            ),
          FadeTransition(
            opacity: animating ? _enterOpacity : kAlwaysCompleteAnimation,
            child: SlideTransition(
              position: enterSlide,
              child: ScaleTransition(
                scale: animating && !reduced
                    ? _enterScale
                    : const AlwaysStoppedAnimation<double>(1.0),
                child: RepaintBoundary(child: _childFor(widget.mode)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InputPanel extends StatelessWidget {
  const _InputPanel({
    required this.controller,
    required this.result,
    required this.onPickCurrency,
    required this.onAddRow,
    required this.onClearRows,
  });

  final CalculatorController controller;
  final RowCalculationResult result;
  final ValueChanged<CalculationRow> onPickCurrency;
  final VoidCallback onAddRow;
  final VoidCallback onClearRows;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return AppPanel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 12, 12),
            child: Row(
              children: [
                Expanded(child: SectionLabel(l10n.inputsLabel)),
                TextButton.icon(
                  key: const Key('clear-rows-button'),
                  onPressed: onClearRows,
                  icon: const Icon(Icons.backspace_outlined, size: 15),
                  label: Text(l10n.clearRows),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.textMuted,
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colors.border),
          _AnimatedRowList(
            controller: controller,
            result: result,
            onPickCurrency: onPickCurrency,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('add-row-button'),
                onPressed: onAddRow,
                icon: const Icon(Icons.add_rounded, size: 17),
                label: Text(l10n.addRow),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedRowEntry {
  _AnimatedRowEntry({required this.row, required this.controller});

  CalculationRow row;
  final AnimationController controller;
  bool removing = false;
}

/// Animates every calculator row smoothly on addition (`+ Satır ekle`),
/// individual deletion (`×`), and full clear (`Satırları temizle`) using
/// [SizeTransition] + [FadeTransition] + [SlideTransition] (280 ms).
class _AnimatedRowList extends StatefulWidget {
  const _AnimatedRowList({
    required this.controller,
    required this.result,
    required this.onPickCurrency,
  });

  final CalculatorController controller;
  final RowCalculationResult result;
  final ValueChanged<CalculationRow> onPickCurrency;

  @override
  State<_AnimatedRowList> createState() => _AnimatedRowListState();
}

class _AnimatedRowListState extends State<_AnimatedRowList>
    with TickerProviderStateMixin {
  final List<_AnimatedRowEntry> _entries = [];

  @override
  void initState() {
    super.initState();
    for (final row in widget.controller.rows) {
      _entries.add(
        _AnimatedRowEntry(
          row: row,
          controller: AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 280),
            value: 1.0,
          ),
        ),
      );
    }
  }

  @override
  void didUpdateWidget(_AnimatedRowList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncRows(widget.controller.rows);
  }

  void _syncRows(List<CalculationRow> currentRows) {
    final currentById = <String, CalculationRow>{
      for (final row in currentRows) row.id: row,
    };
    final enterDuration = AppMotion.of(
      context,
      const Duration(milliseconds: 280),
    );
    final exitDuration = AppMotion.of(
      context,
      const Duration(milliseconds: 260),
    );

    // Update existing entries or start exit animations for removed rows.
    for (final entry in _entries) {
      final updated = currentById[entry.row.id];
      if (updated != null) {
        entry.row = updated;
        if (entry.removing) {
          entry.removing = false;
          entry.controller.duration = enterDuration;
          entry.controller.forward();
        }
      } else if (!entry.removing) {
        entry.removing = true;
        entry.controller.duration = exitDuration;
        entry.controller.reverse().then((_) {
          if (!mounted) return;
          if (_entries.remove(entry)) {
            entry.controller.dispose();
            setState(() {});
          }
        });
      }
    }

    // Add any newly inserted rows with a smooth entrance animation.
    final knownIds = {for (final entry in _entries) entry.row.id};
    for (final row in currentRows) {
      if (!knownIds.contains(row.id)) {
        final anim = AnimationController(
          vsync: this,
          duration: enterDuration,
          value: 0.0,
        );
        _entries.add(_AnimatedRowEntry(row: row, controller: anim));
        anim.forward();
      }
    }
  }

  @override
  void dispose() {
    for (final entry in _entries) {
      entry.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduced = AppMotion.isReduced(context);
    final liveRows = widget.controller.rows;
    final canRemove = liveRows.length > 1;
    var liveIndex = 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < _entries.length; i++)
          Builder(
            builder: (context) {
              final entry = _entries[i];
              final displayIndex = entry.removing ? liveIndex : liveIndex++;
              final curved = CurvedAnimation(
                parent: entry.controller,
                curve: AppMotion.curve,
                reverseCurve: Curves.easeInOutCubic,
              );
              final rowWidget = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (i > 0) Divider(height: 1, color: colors.border),
                  _EditableRow(
                    key: entry.removing
                        ? ValueKey('exiting-${entry.row.id}')
                        : ValueKey(entry.row.id),
                    index: displayIndex,
                    row: entry.row,
                    result: widget.result,
                    canRemove: canRemove && !entry.removing,
                    isExiting: entry.removing,
                    onAmountChanged: (value) =>
                        widget.controller.updateRowAmount(entry.row.id, value),
                    onPickCurrency: () => widget.onPickCurrency(entry.row),
                    onRemove: () => widget.controller.removeRow(entry.row.id),
                    outputCurrency: widget.controller.outputCurrency,
                    rate: widget.controller.conversionRate(
                      entry.row.currency.code,
                      widget.controller.outputCurrency.code,
                    ),
                  ),
                ],
              );

              final animated = SizeTransition(
                sizeFactor: curved,
                alignment: Alignment.topCenter,
                child: FadeTransition(
                  opacity: curved,
                  child: reduced
                      ? rowWidget
                      : SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, -0.14),
                            end: Offset.zero,
                          ).animate(curved),
                          child: rowWidget,
                        ),
                ),
              );

              return entry.removing ? IgnorePointer(child: animated) : animated;
            },
          ),
      ],
    );
  }
}

class _EditableRow extends StatelessWidget {
  const _EditableRow({
    super.key,
    required this.index,
    required this.row,
    required this.result,
    required this.canRemove,
    required this.isExiting,
    required this.onAmountChanged,
    required this.onPickCurrency,
    required this.onRemove,
    required this.outputCurrency,
    required this.rate,
  });

  final int index;
  final CalculationRow row;
  final RowCalculationResult result;
  final bool canRemove;
  final bool isExiting;
  final ValueChanged<String> onAmountChanged;
  final VoidCallback onPickCurrency;
  final VoidCallback onRemove;
  final Currency outputCurrency;
  final double? rate;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final localeName = l10n.localeName;
    final rowError = result.errorForRow(row.id);
    RowBreakdown? breakdown;
    for (final item in result.rows) {
      if (item.row.id == row.id) {
        breakdown = item;
        break;
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 13),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 560;
          final indexLabel = SizedBox(
            width: 30,
            child: Text(
              '${index + 1}'.padLeft(2, '0'),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.textMuted,
                letterSpacing: 0.7,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          );
          final amountField = _AmountField(
            key: isExiting
                ? Key('exiting-amount-${row.id}')
                : Key('row-amount-${row.id}'),
            row: row,
            hasError: rowError != null,
            onChanged: onAmountChanged,
          );
          final currencyButton = _CurrencyButton(
            key: isExiting
                ? Key('exiting-currency-${row.id}')
                : Key('row-currency-${row.id}'),
            currency: row.currency,
            onTap: onPickCurrency,
          );
          final removeButton = IconButton(
            tooltip: l10n.removeRow,
            onPressed: canRemove ? onRemove : null,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.close_rounded,
              size: 17,
              color: canRemove ? colors.textMuted : colors.border,
            ),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    indexLabel,
                    const SizedBox(width: 6),
                    Expanded(child: amountField),
                    const SizedBox(width: 10),
                    currencyButton,
                    const SizedBox(width: 2),
                    removeButton,
                  ],
                )
              else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    indexLabel,
                    const SizedBox(width: 4),
                    Expanded(child: amountField),
                    const SizedBox(width: 4),
                    removeButton,
                  ],
                ),
                const SizedBox(height: 8),
                Row(children: [const SizedBox(width: 34), currencyButton]),
              ],
              AnimatedBannerSlot(
                visible: row.amount.trim().isNotEmpty,
                padding: const EdgeInsets.only(top: 7, left: 36),
                child: AnimatedSwitcher(
                  duration: AppMotion.of(context, AppMotion.fast),
                  layoutBuilder: (currentChild, previousChildren) => Stack(
                    alignment: Alignment.centerLeft,
                    children: [...previousChildren, ?currentChild],
                  ),
                  child: rowError != null
                      ? Row(
                          key: ValueKey('err-${rowErrorText(l10n, rowError)}'),
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              size: 13,
                              color: colors.danger,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                rowErrorText(l10n, rowError),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: colors.danger),
                              ),
                            ),
                          ],
                        )
                      : Wrap(
                          key: const ValueKey('ok'),
                          spacing: 10,
                          runSpacing: 3,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (rate != null)
                              Text(
                                l10n.rowRateLabel(
                                  row.currency.code,
                                  formatUnitRate(rate!, localeName: localeName),
                                  outputCurrency.code,
                                ),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: colors.textMuted,
                                      fontSize: 11,
                                    ),
                              ),
                            if (breakdown?.outputValue != null)
                              Text(
                                l10n.rowEquivalent(
                                  formatAmount(
                                    breakdown!.outputValue!,
                                    outputCurrency,
                                    localeName: localeName,
                                  ),
                                  outputCurrency.code,
                                ),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: colors.textSecondary,
                                      fontSize: 11,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                              ),
                          ],
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AmountField extends StatefulWidget {
  const _AmountField({
    super.key,
    required this.row,
    required this.hasError,
    required this.onChanged,
  });

  final CalculationRow row;
  final bool hasError;
  final ValueChanged<String> onChanged;

  @override
  State<_AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<_AmountField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.row.amount);
  }

  @override
  void didUpdateWidget(_AmountField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.row.amount != _controller.text &&
        !(oldWidget.row.amount == widget.row.amount)) {
      _controller.text = widget.row.amount;
      _controller.selection = TextSelection.collapsed(
        offset: widget.row.amount.length,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return TextField(
      key: const Key('row-amount-field'),
      controller: _controller,
      onChanged: widget.onChanged,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      textInputAction: TextInputAction.done,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        color: widget.hasError ? colors.danger : colors.textPrimary,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.4,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      decoration: InputDecoration(
        hintText: context.l10n.amountHint,
        hintStyle: TextStyle(
          color: colors.textMuted,
          fontWeight: FontWeight.w400,
        ),
        filled: false,
        isDense: true,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
      ),
    );
  }
}

class _CurrencyButton extends StatelessWidget {
  const _CurrencyButton({
    super.key,
    required this.currency,
    required this.onTap,
  });

  final Currency currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduced = AppMotion.isReduced(context);
    return InteractiveSurface(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      color: colors.surfaceMuted,
      hoverColor: colors.surfaceRaised,
      borderColor: colors.border,
      hoverBorderColor: colors.borderStrong,
      pressScale: 0.95,
      child: SizedBox(
        height: 40,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: ClipRect(
            child: AnimatedSwitcher(
              duration: AppMotion.of(
                context,
                const Duration(milliseconds: 260),
              ),
              switchInCurve: AppMotion.curve,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                if (reduced) {
                  return FadeTransition(opacity: animation, child: child);
                }
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.25),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Row(
                key: ValueKey(currency.code),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    currency.symbol,
                    style: TextStyle(
                      color: currency.isCrypto
                          ? colors.warning
                          : colors.textMuted,
                      fontSize: currency.symbol.length > 2 ? 10 : 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    currency.code,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colors.textPrimary,
                      letterSpacing: 0.35,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Icon(
                    Icons.unfold_more_rounded,
                    size: 15,
                    color: colors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
    required this.controller,
    required this.result,
    required this.saving,
    required this.onPickOutput,
    required this.onSave,
  });

  final CalculatorController controller;
  final RowCalculationResult result;
  final bool saving;
  final VoidCallback onPickOutput;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final localeName = l10n.localeName;
    final reduced = AppMotion.isReduced(context);
    final output = controller.outputCurrency;
    final hasRowError = result.hasRowErrors;
    final globalError = result.error;
    final valid = result.isValid;
    final showValue = valid && result.total != null;
    final errorText = globalError != null
        ? rowErrorText(l10n, globalError)
        : hasRowError
        ? l10n.resultInvalid
        : result.isEmpty
        ? l10n.resultEmpty
        : null;
    final totalText = showValue
        ? formatAmount(result.total!, output, localeName: localeName)
        : '—';

    return AppPanel(
      color: colors.surfaceRaised,
      borderColor: colors.borderStrong,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: SectionLabel(l10n.result)),
              _OutputCurrencyButton(currency: output, onTap: onPickOutput),
            ],
          ),
          const SizedBox(height: 22),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                AnimatedValueText(
                  text: totalText,
                  textKey: const Key('result-value'),
                  scaleAlignment: Alignment.centerLeft,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: valid ? colors.textPrimary : colors.textMuted,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -1.4,
                    height: 1.05,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: ClipRect(
                    child: AnimatedSwitcher(
                      duration: AppMotion.of(
                        context,
                        const Duration(milliseconds: 260),
                      ),
                      switchInCurve: AppMotion.curve,
                      transitionBuilder: (child, animation) => reduced
                          ? FadeTransition(opacity: animation, child: child)
                          : FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.25),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            ),
                      child: Text(
                        output.code,
                        key: ValueKey(output.code),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: colors.textMuted,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.5,
                            ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          AnimatedSwitcher(
            duration: AppMotion.of(context, AppMotion.fast),
            layoutBuilder: (currentChild, previousChildren) => Stack(
              alignment: Alignment.centerLeft,
              children: [...previousChildren, ?currentChild],
            ),
            child: errorText != null
                ? Text(
                    errorText,
                    key: const Key('result-status'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: hasRowError || globalError != null
                          ? colors.danger
                          : colors.textMuted,
                      height: 1.4,
                    ),
                  )
                : Text(
                    '≈ ${formatAmount(result.totalUsd ?? 0, CurrencyCatalog.fiatCurrency('USD'), localeName: localeName)} USD',
                    key: const Key('result-usd'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: colors.border),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SoftChip(
                label: controller.ratesFetchedAt == null
                    ? l10n.noRateSnapshot
                    : formatTimestamp(
                        controller.ratesFetchedAt,
                        localeName: localeName,
                      ),
                icon: controller.isUsingCachedRates
                    ? Icons.cloud_off_rounded
                    : Icons.sensors_rounded,
                color: controller.isUsingCachedRates
                    ? colors.warning
                    : colors.positive,
                background: controller.isUsingCachedRates
                    ? colors.warningSoft
                    : colors.positiveSoft,
              ),
              SoftChip(label: l10n.usdReferenceNote, color: colors.textMuted),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('save-history-button'),
            onPressed: controller.canSaveCalculation && !saving ? onSave : null,
            icon: AnimatedSwitcher(
              duration: AppMotion.of(context, AppMotion.fast),
              child: saving
                  ? const SizedBox(
                      key: ValueKey('saving'),
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(
                      Icons.history_rounded,
                      key: ValueKey('save-icon'),
                      size: 17,
                    ),
            ),
            label: Text(l10n.saveToHistory),
          ),
        ],
      ),
    );
  }
}

class _OutputCurrencyButton extends StatelessWidget {
  const _OutputCurrencyButton({required this.currency, required this.onTap});

  final Currency currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduced = AppMotion.isReduced(context);
    return InteractiveSurface(
      inkKey: const Key('output-currency-button'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      color: colors.surface,
      hoverColor: colors.surfaceMuted,
      borderColor: colors.border,
      hoverBorderColor: colors.borderStrong,
      pressScale: 0.95,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      child: ClipRect(
        child: AnimatedSwitcher(
          duration: AppMotion.of(context, const Duration(milliseconds: 260)),
          switchInCurve: AppMotion.curve,
          transitionBuilder: (child, animation) => reduced
              ? FadeTransition(opacity: animation, child: child)
              : FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.25),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
          child: Row(
            key: ValueKey(currency.code),
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                currency.code,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: colors.textPrimary, letterSpacing: 0.4),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.unfold_more_rounded,
                size: 14,
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
