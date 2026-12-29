import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../logic/row_calculator.dart';
import '../models/currency.dart';
import '../models/currency_catalog.dart';
import '../providers/asset_quotes_controller.dart';
import '../providers/calculator_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatting.dart';
import '../widgets/currency_picker_dialog.dart';
import '../widgets/motion.dart';
import '../widgets/panel.dart';

/// Fast, single-frame 3-currency simultaneous converter with a symmetric 3×4
/// in-app numpad and physical keyboard support.
///
/// All conversions pass through [RowCalculator] using the single implicit USD
/// reference. Missing rates remain unavailable (`—`) and are never fabricated.
class QuickConversionPanel extends StatefulWidget {
  const QuickConversionPanel({super.key});

  @override
  State<QuickConversionPanel> createState() => _QuickConversionPanelState();
}

class _QuickConversionPanelState extends State<QuickConversionPanel> {
  static const int _maxDigits = 15;

  final FocusNode _focusNode = FocusNode(debugLabel: 'quick-conversion-focus');

  int _activeIndex = 0;
  String _rawInput = '100';
  bool _replaceOnNextInput = true;
  double _swapTurns = 0;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  List<Currency> _quickCurrencies(CalculatorController controller) {
    final map = <String, Currency>{
      for (final currency in controller.currencies) currency.code: currency,
      for (final metal in CurrencyCatalog.metals) metal.code: metal,
    };
    return List<Currency>.unmodifiable(map.values);
  }

  Currency _resolveCurrency(
    String code,
    CalculatorController controller,
    List<Currency> quickCurrencies,
  ) {
    for (final currency in quickCurrencies) {
      if (currency.code == code) return currency;
    }
    return controller.currencyByCode(code) ??
        CurrencyCatalog.fiatCurrency(code);
  }

  Map<String, double> _units(
    CalculatorController controller,
    AssetQuotesController assets,
  ) {
    final units = <String, double>{...controller.unitsPerUsd};
    for (final entry in assets.metalUnitsPerUsd.entries) {
      units.putIfAbsent(entry.key, () => entry.value);
    }
    return units;
  }

  void _selectRow(
    int index, {
    required List<Currency> rowCurrencies,
    required Map<String, double> units,
  }) {
    _focusNode.requestFocus();
    if (index == _activeIndex) return;

    final currentAmount = double.tryParse(_rawInput);
    String nextInput = _rawInput;
    if (currentAmount != null) {
      final converted = const RowCalculator().convert(
        amount: currentAmount,
        fromCurrency: rowCurrencies[_activeIndex].code,
        toCurrency: rowCurrencies[index].code,
        unitsPerUsd: units,
      );
      if (converted != null && converted.isFinite) {
        nextInput = _editableDecimalString(converted, rowCurrencies[index]);
      }
    }

    setState(() {
      _activeIndex = index;
      _rawInput = nextInput;
      _replaceOnNextInput = true;
    });
  }

  void _swapWithNextRow(int index, int rowCount) {
    if (rowCount < 2) return;
    _focusNode.requestFocus();
    final targetIndex = (index + 1) % rowCount;
    context.read<CalculatorController>().swapQuickCurrencies(
      index,
      targetIndex,
    );
    setState(() {
      _swapTurns += 0.5;
    });
  }

  Future<void> _pickCurrencyForRow(
    int index, {
    required Currency current,
    required List<Currency> quickCurrencies,
  }) async {
    final controller = context.read<CalculatorController>();
    final selected = await showCurrencyPicker(
      context,
      currencies: quickCurrencies,
      selected: current,
      title: context.l10n.selectCurrency,
      favoriteCodes: [
        for (final currency in controller.favoriteCurrencies) currency.code,
      ],
      onFavoriteToggle: controller.toggleCurrencyFavorite,
    );
    if (!mounted) return;
    _focusNode.requestFocus();
    if (selected == null) return;
    controller.setQuickCurrencyCode(index, selected.code);
  }

  void _appendDigit(String digit) {
    _focusNode.requestFocus();
    setState(() {
      if (_replaceOnNextInput || _rawInput == '0') {
        _rawInput = digit;
        _replaceOnNextInput = false;
        return;
      }
      final digitCount = _rawInput.replaceAll('.', '').length;
      if (digitCount >= _maxDigits) return;
      _rawInput = '$_rawInput$digit';
    });
  }

  void _appendDecimal() {
    _focusNode.requestFocus();
    setState(() {
      if (_replaceOnNextInput) {
        _rawInput = '0.';
        _replaceOnNextInput = false;
        return;
      }
      if (_rawInput.contains('.')) return;
      _rawInput = _rawInput.isEmpty ? '0.' : '$_rawInput.';
    });
  }

  void _backspace() {
    _focusNode.requestFocus();
    setState(() {
      _replaceOnNextInput = false;
      if (_rawInput.length <= 1) {
        _rawInput = '0';
        _replaceOnNextInput = true;
        return;
      }
      _rawInput = _rawInput.substring(0, _rawInput.length - 1);
      if (_rawInput.isEmpty || _rawInput == '-') {
        _rawInput = '0';
        _replaceOnNextInput = true;
      }
    });
  }

  void _clear() {
    _focusNode.requestFocus();
    setState(() {
      _rawInput = '0';
      _replaceOnNextInput = true;
    });
  }

  void _moveActiveRow(
    int delta, {
    required List<Currency> rowCurrencies,
    required Map<String, double> units,
  }) {
    final nextIndex = (_activeIndex + delta).clamp(0, rowCurrencies.length - 1);
    if (nextIndex == _activeIndex) return;
    _selectRow(nextIndex, rowCurrencies: rowCurrencies, units: units);
  }

  KeyEventResult _handleKeyEvent(
    FocusNode node,
    KeyEvent event, {
    required List<Currency> rowCurrencies,
    required Map<String, double> units,
  }) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final hardware = HardwareKeyboard.instance;
    if (hardware.isControlPressed ||
        hardware.isMetaPressed ||
        hardware.isAltPressed) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;
    final digit = _digitForKey(key, event.character);
    if (digit != null) {
      _appendDigit(digit);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.period ||
        key == LogicalKeyboardKey.comma ||
        key == LogicalKeyboardKey.numpadDecimal ||
        key == LogicalKeyboardKey.numpadComma ||
        event.character == '.' ||
        event.character == ',') {
      _appendDecimal();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.backspace) {
      _backspace();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape || key == LogicalKeyboardKey.delete) {
      _clear();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _moveActiveRow(-1, rowCurrencies: rowCurrencies, units: units);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      _moveActiveRow(1, rowCurrencies: rowCurrencies, units: units);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CalculatorController>();
    final assets = context.watch<AssetQuotesController>();
    final l10n = context.l10n;
    final localeName = l10n.localeName;
    final decimalSeparator = l10n.decimalSeparator;
    final quickCurrencies = _quickCurrencies(controller);
    final codes = controller.quickCurrencyCodes;
    final rowCurrencies = [
      for (final code in codes)
        _resolveCurrency(code, controller, quickCurrencies),
    ];
    final units = _units(controller, assets);
    final safeActiveIndex = _activeIndex.clamp(0, rowCurrencies.length - 1);
    final activeAmount = double.tryParse(_rawInput);
    final activeCode = rowCurrencies[safeActiveIndex].code;
    final hasClearableValue = _rawInput.isNotEmpty && _rawInput != '0';
    final missingRateCodes = <String>[
      for (final currency in rowCurrencies)
        if (currency.code != 'USD' && !units.containsKey(currency.code))
          currency.code,
    ];
    final hasMissingRates =
        missingRateCodes.isNotEmpty &&
        !controller.isLoadingRates &&
        !assets.isLoading;

    String displayAmountFor(int index) {
      if (index == safeActiveIndex) {
        return _formatRawInput(_rawInput, localeName, decimalSeparator);
      }
      if (activeAmount == null) return '—';
      final converted = const RowCalculator().convert(
        amount: activeAmount,
        fromCurrency: activeCode,
        toCurrency: rowCurrencies[index].code,
        unitsPerUsd: units,
      );
      if (converted == null) return '—';
      return formatAmount(
        converted,
        rowCurrencies[index],
        localeName: localeName,
      );
    }

    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: (node, event) => _handleKeyEvent(
        node,
        event,
        rowCurrencies: rowCurrencies,
        units: units,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          final landscapeCompact = width >= 600 && height < 480;
          final compactHeight = height < 560;
          final isDesktopCanvas = width >= 700 && !landscapeCompact;
          final horizontalPadding = isDesktopCanvas
              ? 28.0
              : width < 360
              ? 12.0
              : 16.0;
          final verticalPadding = landscapeCompact
              ? 10.0
              : compactHeight
              ? 10.0
              : isDesktopCanvas
              ? 20.0
              : 14.0;
          final rowGap = landscapeCompact || compactHeight ? 6.0 : 9.0;
          final sectionGap = compactHeight ? 12.0 : 16.0;

          final rowsColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < rowCurrencies.length; index++) ...[
                if (index > 0) SizedBox(height: rowGap),
                Expanded(
                  child: _QuickCurrencyRow(
                    key: Key('quick-row-$index'),
                    index: index,
                    currency: rowCurrencies[index],
                    amountText: displayAmountFor(index),
                    isActive: index == _activeIndex,
                    hasClearableValue: hasClearableValue,
                    swapTurns: _swapTurns,
                    compact: landscapeCompact || compactHeight,
                    onTapRow: () => _selectRow(
                      index,
                      rowCurrencies: rowCurrencies,
                      units: units,
                    ),
                    onTapCurrency: () => _pickCurrencyForRow(
                      index,
                      current: rowCurrencies[index],
                      quickCurrencies: quickCurrencies,
                    ),
                    onSwap: () => _swapWithNextRow(index, rowCurrencies.length),
                    onClear: _clear,
                  ),
                ),
              ],
            ],
          );

          final numpad = _QuickNumpad(
            decimalSeparator: decimalSeparator,
            compact: landscapeCompact || compactHeight,
            onDigit: _appendDigit,
            onDecimal: _appendDecimal,
            onBackspace: _backspace,
            onClear: _clear,
          );

          final missingBanner = AnimatedBannerSlot(
            visible: hasMissingRates,
            padding: const EdgeInsets.only(bottom: 8),
            child: NoticeBanner(
              icon: Icons.cloud_off_rounded,
              tone: NoticeTone.warning,
              message: l10n.quickNoRate,
              action: TextButton(
                key: const Key('quick-retry-rates'),
                onPressed: controller.refreshAllData,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                ),
                child: Text(l10n.retry),
              ),
            ),
          );

          if (landscapeCompact) {
            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 780),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      missingBanner,
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(flex: 11, child: rowsColumn),
                            const SizedBox(width: 12),
                            Expanded(flex: 9, child: numpad),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: verticalPadding,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 512,
                  maxHeight: isDesktopCanvas ? 640 : double.infinity,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    missingBanner,
                    Expanded(flex: 40, child: rowsColumn),
                    SizedBox(height: sectionGap),
                    Expanded(flex: 60, child: numpad),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _QuickCurrencyRow extends StatefulWidget {
  const _QuickCurrencyRow({
    super.key,
    required this.index,
    required this.currency,
    required this.amountText,
    required this.isActive,
    required this.hasClearableValue,
    required this.swapTurns,
    required this.compact,
    required this.onTapRow,
    required this.onTapCurrency,
    required this.onSwap,
    required this.onClear,
  });

  final int index;
  final Currency currency;
  final String amountText;
  final bool isActive;
  final bool hasClearableValue;
  final double swapTurns;
  final bool compact;
  final VoidCallback onTapRow;
  final VoidCallback onTapCurrency;
  final VoidCallback onSwap;
  final VoidCallback onClear;

  @override
  State<_QuickCurrencyRow> createState() => _QuickCurrencyRowState();
}

class _QuickCurrencyRowState extends State<_QuickCurrencyRow> {
  bool _hovered = false;
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final reduced = AppMotion.isReduced(context);
    final isActive = widget.isActive;
    final compact = widget.compact;
    final currency = widget.currency;
    final unavailable = widget.amountText == '—';
    final amountColor = unavailable
        ? colors.textMuted
        : isActive
        ? colors.textPrimary
        : colors.textPrimary.withValues(alpha: 0.78);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _pressed && !reduced ? 0.985 : 1.0,
        duration: AppMotion.of(context, AppMotion.fast),
        curve: AppMotion.curve,
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.normal),
          curve: AppMotion.curve,
          decoration: BoxDecoration(
            color: isActive
                ? colors.surfaceRaised
                : _hovered
                ? colors.surfaceMuted
                : colors.surface,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: isActive
                  ? colors.accent.withValues(alpha: 0.62)
                  : _hovered
                  ? colors.borderStrong
                  : colors.border,
              width: isActive ? 1.25 : 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: widget.onTapRow,
              onTapDown: (_) => _setPressed(true),
              onTapUp: (_) => _setPressed(false),
              onTapCancel: () => _setPressed(false),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 12 : 16,
                  vertical: compact ? 6 : 10,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AnimatedContainer(
                      duration: AppMotion.of(context, AppMotion.normal),
                      curve: AppMotion.curve,
                      width: 2.5,
                      height: isActive ? (compact ? 22 : 28) : 0,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: isActive ? colors.accent : Colors.transparent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    InteractiveSurface(
                      inkKey: Key('quick-currency-${widget.index}'),
                      onTap: widget.onTapCurrency,
                      borderRadius: BorderRadius.circular(8),
                      hoverColor: colors.surfaceMuted,
                      pressScale: 0.95,
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 4 : 6,
                        vertical: compact ? 4 : 6,
                      ),
                      child: AnimatedSwitcher(
                        duration: AppMotion.of(context, AppMotion.fast),
                        switchInCurve: AppMotion.curve,
                        transitionBuilder: (child, animation) =>
                            FadeTransition(opacity: animation, child: child),
                        child: Row(
                          key: ValueKey(currency.code),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              currency.symbol,
                              style: TextStyle(
                                color: currency.isMetal
                                    ? colors.accentStrong
                                    : currency.isCrypto
                                    ? colors.warning
                                    : isActive
                                    ? colors.accent
                                    : colors.textMuted,
                                fontSize: currency.symbol.length > 2
                                    ? 11
                                    : (compact ? 15 : 17),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              currency.code,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: colors.textPrimary,
                                    fontSize: compact ? 14 : 15.5,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.35,
                                  ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: compact ? 16 : 18,
                              color: colors.textMuted,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: AnimatedValueText(
                            text: widget.amountText,
                            textKey: Key('quick-amount-${widget.index}'),
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  color: amountColor,
                                  fontSize: compact ? 24 : 30,
                                  fontWeight: isActive
                                      ? FontWeight.w500
                                      : FontWeight.w400,
                                  letterSpacing: -0.9,
                                  height: 1.05,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                          ),
                        ),
                      ),
                    ),
                    AnimatedSize(
                      duration: AppMotion.of(context, AppMotion.fast),
                      curve: AppMotion.curve,
                      child: isActive
                          ? Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Tooltip(
                                    message: l10n.quickSwap,
                                    child: InteractiveSurface(
                                      inkKey: const Key('quick-swap-button'),
                                      onTap: widget.onSwap,
                                      borderRadius: BorderRadius.circular(8),
                                      color: colors.surfaceMuted,
                                      hoverColor: colors.accentSoft,
                                      borderColor: colors.border,
                                      hoverBorderColor: colors.borderStrong,
                                      pressScale: 0.90,
                                      child: SizedBox(
                                        width: compact ? 26 : 30,
                                        height: compact ? 26 : 30,
                                        child: AnimatedRotation(
                                          turns: reduced ? 0 : widget.swapTurns,
                                          duration: AppMotion.of(
                                            context,
                                            AppMotion.normal,
                                          ),
                                          curve: AppMotion.emphasizedCurve,
                                          child: Icon(
                                            Icons.swap_vert_rounded,
                                            size: compact ? 14 : 16,
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Tooltip(
                                    message: l10n.clearRows,
                                    child: InteractiveSurface(
                                      inkKey: const Key('numpad-clear'),
                                      onTap: widget.onClear,
                                      borderRadius: BorderRadius.circular(8),
                                      color: colors.surfaceMuted,
                                      hoverColor: colors.surface,
                                      borderColor: colors.border,
                                      hoverBorderColor: colors.borderStrong,
                                      pressScale: 0.90,
                                      child: SizedBox(
                                        width: compact ? 26 : 30,
                                        height: compact ? 26 : 30,
                                        child: Icon(
                                          Icons.close_rounded,
                                          size: compact ? 14 : 16,
                                          color: widget.hasClearableValue
                                              ? colors.textSecondary
                                              : colors.textMuted.withValues(
                                                  alpha: 0.55,
                                                ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickNumpad extends StatelessWidget {
  const _QuickNumpad({
    required this.decimalSeparator,
    required this.compact,
    required this.onDigit,
    required this.onDecimal,
    required this.onBackspace,
    required this.onClear,
  });

  final String decimalSeparator;
  final bool compact;
  final ValueChanged<String> onDigit;
  final VoidCallback onDecimal;
  final VoidCallback onBackspace;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final gap = compact ? 6.0 : 9.0;

    Widget digitKey(String digit) {
      return Expanded(
        child: _NumpadKey(
          key: Key('numpad-$digit'),
          label: digit,
          compact: compact,
          onTap: () => onDigit(digit),
        ),
      );
    }

    Widget rowOf(List<Widget> children) {
      return Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) SizedBox(width: gap),
              children[i],
            ],
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        rowOf([digitKey('7'), digitKey('8'), digitKey('9')]),
        SizedBox(height: gap),
        rowOf([digitKey('4'), digitKey('5'), digitKey('6')]),
        SizedBox(height: gap),
        rowOf([digitKey('1'), digitKey('2'), digitKey('3')]),
        SizedBox(height: gap),
        rowOf([
          Expanded(
            child: _NumpadKey(
              key: const Key('numpad-decimal'),
              label: decimalSeparator,
              muted: true,
              compact: compact,
              onTap: onDecimal,
            ),
          ),
          digitKey('0'),
          Expanded(
            child: _NumpadKey(
              key: const Key('numpad-backspace'),
              icon: Icons.backspace_outlined,
              muted: true,
              compact: compact,
              onTap: onBackspace,
              onLongPress: onClear,
            ),
          ),
        ]),
      ],
    );
  }
}

class _NumpadKey extends StatefulWidget {
  const _NumpadKey({
    super.key,
    this.label,
    this.icon,
    this.muted = false,
    required this.compact,
    required this.onTap,
    this.onLongPress,
  });

  final String? label;
  final IconData? icon;
  final bool muted;
  final bool compact;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  State<_NumpadKey> createState() => _NumpadKeyState();
}

class _NumpadKeyState extends State<_NumpadKey> {
  bool _hovered = false;
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduced = AppMotion.isReduced(context);
    final duration = AppMotion.of(
      context,
      Duration(milliseconds: _pressed ? 90 : 180),
    );
    final background = _pressed
        ? colors.surfaceRaised
        : _hovered
        ? (widget.muted ? colors.surfaceRaised : colors.surfaceMuted)
        : widget.muted
        ? colors.surfaceMuted
        : colors.surface;
    final borderColor = _pressed || _hovered
        ? colors.borderStrong
        : colors.border;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _pressed && !reduced ? 0.94 : 1.0,
        duration: duration,
        curve: AppMotion.curve,
        child: AnimatedContainer(
          duration: duration,
          curve: AppMotion.curve,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            child: InkWell(
              onTap: widget.onTap,
              onLongPress: widget.onLongPress,
              onTapDown: (_) => _setPressed(true),
              onTapUp: (_) => _setPressed(false),
              onTapCancel: () => _setPressed(false),
              borderRadius: BorderRadius.circular(11),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    child: widget.icon != null
                        ? Icon(
                            widget.icon,
                            size: widget.compact ? 18 : 21,
                            color: colors.textSecondary,
                          )
                        : Text(
                            widget.label ?? '',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: widget.muted
                                      ? colors.textSecondary
                                      : colors.textPrimary,
                                  fontSize: widget.compact ? 20 : 23,
                                  fontWeight: widget.muted
                                      ? FontWeight.w500
                                      : FontWeight.w400,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                          ),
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

String? _digitForKey(LogicalKeyboardKey key, String? character) {
  if (key == LogicalKeyboardKey.digit0 || key == LogicalKeyboardKey.numpad0) {
    return '0';
  }
  if (key == LogicalKeyboardKey.digit1 || key == LogicalKeyboardKey.numpad1) {
    return '1';
  }
  if (key == LogicalKeyboardKey.digit2 || key == LogicalKeyboardKey.numpad2) {
    return '2';
  }
  if (key == LogicalKeyboardKey.digit3 || key == LogicalKeyboardKey.numpad3) {
    return '3';
  }
  if (key == LogicalKeyboardKey.digit4 || key == LogicalKeyboardKey.numpad4) {
    return '4';
  }
  if (key == LogicalKeyboardKey.digit5 || key == LogicalKeyboardKey.numpad5) {
    return '5';
  }
  if (key == LogicalKeyboardKey.digit6 || key == LogicalKeyboardKey.numpad6) {
    return '6';
  }
  if (key == LogicalKeyboardKey.digit7 || key == LogicalKeyboardKey.numpad7) {
    return '7';
  }
  if (key == LogicalKeyboardKey.digit8 || key == LogicalKeyboardKey.numpad8) {
    return '8';
  }
  if (key == LogicalKeyboardKey.digit9 || key == LogicalKeyboardKey.numpad9) {
    return '9';
  }
  if (character != null &&
      character.length == 1 &&
      character.codeUnitAt(0) >= 0x30 &&
      character.codeUnitAt(0) <= 0x39) {
    return character;
  }
  return null;
}

String _formatRawInput(String raw, String localeName, String decimalSeparator) {
  if (raw.isEmpty) return '0';
  final parts = raw.split('.');
  final intPart = parts.first.isEmpty ? '0' : parts.first;
  final parsedInt = int.tryParse(intPart);
  final formattedInt = parsedInt != null
      ? NumberFormat.decimalPattern(localeName).format(parsedInt)
      : intPart;
  if (parts.length == 1) return formattedInt;
  return '$formattedInt$decimalSeparator${parts[1]}';
}

String _editableDecimalString(double value, Currency currency) {
  if (!value.isFinite) return '0';
  final abs = value.abs();
  final decimals = currency.isCrypto
      ? (abs >= 1000
            ? 2
            : abs >= 1
            ? 4
            : 6)
      : (abs > 0 && abs < 0.01 ? 6 : 2);
  final fixed = value.toStringAsFixed(decimals);
  if (!fixed.contains('.')) return fixed;
  final trimmed = fixed
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
  return trimmed.isEmpty || trimmed == '-0' ? '0' : trimmed;
}
