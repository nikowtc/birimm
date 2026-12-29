import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/currency.dart';
import '../models/rate_status.dart';
import '../providers/asset_quotes_controller.dart';
import '../providers/calculator_controller.dart';
import '../providers/markets_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/motion.dart';
import '../widgets/panel.dart';
import 'calculator_screen.dart';
import 'favorites_screen.dart';
import 'history_screen.dart';
import 'markets_screen.dart';
import 'settings_screen.dart';

/// The app shell: a compact rail on desktop and bottom navigation on phones.
///
/// Every destination owns an explicit [ScrollController]. No screen relies on
/// the shared [PrimaryScrollController], which previously made Flutter's
/// automatic desktop scrollbar attach to several scroll positions at once.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _index = 0;
  bool _ready = false;
  CalculatorMode _calculatorMode = CalculatorMode.quick;

  late final CalculatorController _calculator;
  late final MarketsController _markets;
  late final AssetQuotesController _assets;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _calculator = context.read<CalculatorController>();
    _markets = context.read<MarketsController>();
    _assets = context.read<AssetQuotesController>();
    _markets.addListener(_syncMarketData);
    _assets.addListener(_syncAssetData);
    _calculator.refreshMarketData = _markets.refresh;
    _calculator.refreshAssetQuotes = _assets.refresh;
    unawaited(_bootstrap());
  }

  Future<void> _bootstrap() async {
    final started = DateTime.now();
    try {
      await Future.wait([
        _calculator.initialize(),
        _markets.initialize(),
        _assets.initialize(),
      ], eagerError: false);
      _syncMarketData();
      _syncAssetData();
    } finally {
      final elapsed = DateTime.now().difference(started);
      const minimumSplash = Duration(milliseconds: 350);
      if (elapsed < minimumSplash) {
        await Future<void>.delayed(minimumSplash - elapsed);
      }
      if (mounted) {
        setState(() => _ready = true);
        unawaited(_calculator.refreshRatesIfStale());
        unawaited(_markets.refreshIfStale());
        unawaited(_assets.refreshIfStale());
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final visible = state == AppLifecycleState.resumed;
    if (visible) {
      _calculator.resumeAutoRefresh();
      _markets.resumeAutoRefresh();
      _assets.resumeAutoRefresh();
      unawaited(_calculator.refreshRatesIfStale());
      unawaited(_markets.refreshIfStale());
      unawaited(_assets.refreshIfStale());
    } else {
      _calculator.pauseAutoRefresh();
      _markets.pauseAutoRefresh();
      _assets.pauseAutoRefresh();
    }
  }

  void _syncMarketData() {
    _calculator.syncMarketData(
      _markets.snapshot,
      status: _markets.status,
      error: _markets.errorMessage,
    );
  }

  void _syncAssetData() {
    _calculator.syncAssetQuotes(
      _assets.snapshot,
      status: _assets.metalStatus,
      error: _assets.errorMessage,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _markets.removeListener(_syncMarketData);
    _assets.removeListener(_syncAssetData);
    _calculator.refreshMarketData = null;
    _calculator.refreshAssetQuotes = null;
    super.dispose();
  }

  void _select(int index) {
    if (index == _index) return;
    setState(() => _index = index);
  }

  void _addCurrency(Currency currency) {
    _calculator.addRow(currency: currency, amount: '1');
    setState(() => _index = 0);
    _showMessage(context.l10n.addedCurrencyToCalculator(currency.code));
  }

  void _setOutputCurrency(Currency currency) {
    _calculator.setOutputCurrency(currency);
    setState(() => _index = 0);
    _showMessage(context.l10n.outputCurrencyChanged(currency.code));
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDesktop = MediaQuery.sizeOf(context).width >= 960;
    final reduced = AppMotion.isReduced(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: DecoratedBox(
        decoration: BoxDecoration(color: colors.background),
        child: SafeArea(
          bottom: false,
          child: AnimatedSwitcher(
            duration: AppMotion.of(context, AppMotion.emphasis),
            switchInCurve: AppMotion.curve,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              if (reduced) {
                return FadeTransition(opacity: animation, child: child);
              }
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.985, end: 1.0).animate(
                    CurvedAnimation(parent: animation, curve: AppMotion.curve),
                  ),
                  child: child,
                ),
              );
            },
            child: !_ready
                ? const _SplashScreen(key: ValueKey('splash'))
                : LayoutBuilder(
                    key: const ValueKey('home'),
                    builder: (context, constraints) {
                      final desktop = constraints.maxWidth >= 960;
                      if (desktop) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _DesktopRail(
                              index: _index,
                              destinations: _destinations(context),
                              onSelected: _select,
                            ),
                            Expanded(child: _pageStack(verticalAxis: true)),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          _MobileBrandBar(
                            showModeSwitch: _index == 0,
                            mode: _calculatorMode,
                            onModeChanged: (mode) =>
                                setState(() => _calculatorMode = mode),
                          ),
                          Expanded(child: _pageStack(verticalAxis: false)),
                        ],
                      );
                    },
                  ),
          ),
        ),
      ),
      bottomNavigationBar: _ready && !isDesktop
          ? _MobileNavigation(
              index: _index,
              destinations: _destinations(context),
              onSelected: _select,
            )
          : null,
    );
  }

  Widget _pageStack({required bool verticalAxis}) {
    return _AnimatedDestinationStack(
      key: const Key('page-stack'),
      index: _index,
      verticalAxis: verticalAxis,
      children: [
        CalculatorScreen(
          mode: _calculatorMode,
          onModeChanged: (mode) => setState(() => _calculatorMode = mode),
        ),
        MarketsScreen(
          onAddCurrency: _addCurrency,
          onSetOutput: _setOutputCurrency,
        ),
        FavoritesScreen(
          onAddCurrency: _addCurrency,
          onSetOutput: _setOutputCurrency,
          onBrowseMarkets: () => _select(1),
        ),
        HistoryScreen(onGoToCalculator: () => _select(0)),
        const SettingsScreen(),
      ],
    );
  }

  List<_Destination> _destinations(BuildContext context) {
    final l10n = context.l10n;
    return [
      _Destination(
        key: const Key('nav-calculator'),
        icon: Icons.calculate_outlined,
        selectedIcon: Icons.calculate_rounded,
        label: l10n.navCalculator,
      ),
      _Destination(
        key: const Key('nav-markets'),
        icon: Icons.candlestick_chart_outlined,
        selectedIcon: Icons.candlestick_chart_rounded,
        label: l10n.navMarkets,
      ),
      _Destination(
        key: const Key('nav-favorites'),
        icon: Icons.star_border_rounded,
        selectedIcon: Icons.star_rounded,
        label: l10n.navFavorites,
      ),
      _Destination(
        key: const Key('nav-history'),
        icon: Icons.history_rounded,
        selectedIcon: Icons.history_rounded,
        label: l10n.navHistory,
      ),
      _Destination(
        key: const Key('nav-settings'),
        icon: Icons.tune_rounded,
        selectedIcon: Icons.tune_rounded,
        label: l10n.navSettings,
      ),
    ];
  }
}

/// Keeps all destination subtrees and their [ScrollController]s alive while
/// playing a non-overlapping fade-through transition (0–35% exit, 35–100% enter)
/// with a constant wrapper hierarchy so switching tabs never triggers
/// reparenting jank or double-image ghosting.
class _AnimatedDestinationStack extends StatefulWidget {
  const _AnimatedDestinationStack({
    super.key,
    required this.index,
    required this.verticalAxis,
    required this.children,
  });

  final int index;
  final bool verticalAxis;
  final List<Widget> children;

  @override
  State<_AnimatedDestinationStack> createState() =>
      _AnimatedDestinationStackState();
}

class _AnimatedDestinationStackState extends State<_AnimatedDestinationStack>
    with SingleTickerProviderStateMixin {
  static const Animation<Offset> _zeroOffset = AlwaysStoppedAnimation<Offset>(
    Offset.zero,
  );
  static const Animation<double> _unitScale = AlwaysStoppedAnimation<double>(
    1.0,
  );

  late final AnimationController _controller;
  late final Animation<double> _exitOpacity;
  late final Animation<double> _enterOpacity;
  late final Animation<double> _enterScale;
  int? _previousIndex;
  int _direction = 1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.normal,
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
    if (status == AnimationStatus.completed && _previousIndex != null) {
      setState(() => _previousIndex = null);
    }
  }

  @override
  void didUpdateWidget(_AnimatedDestinationStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _direction = widget.index > oldWidget.index ? 1 : -1;
      _previousIndex = oldWidget.index;
      _controller.duration = AppMotion.of(context, AppMotion.normal);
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

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.isReduced(context);
    final animating = _controller.isAnimating;

    final enterSlide = animating && !reduced
        ? Tween<Offset>(
            begin: widget.verticalAxis
                ? Offset(0, 0.032 * _direction)
                : Offset(0.04 * _direction, 0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: _controller,
              curve: const Interval(0.35, 1.0, curve: AppMotion.curve),
            ),
          )
        : _zeroOffset;

    final exitSlide = animating && !reduced
        ? Tween<Offset>(
            begin: Offset.zero,
            end: widget.verticalAxis
                ? Offset(0, -0.014 * _direction)
                : Offset(-0.018 * _direction, 0),
          ).animate(
            CurvedAnimation(
              parent: _controller,
              curve: const Interval(0.0, 0.35, curve: Curves.easeInCubic),
            ),
          )
        : _zeroOffset;

    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (var i = 0; i < widget.children.length; i++)
            _buildSlot(
              i,
              widget.children[i],
              animating: animating,
              reduced: reduced,
              enterSlide: enterSlide,
              exitSlide: exitSlide,
            ),
        ],
      ),
    );
  }

  Widget _buildSlot(
    int i,
    Widget child, {
    required bool animating,
    required bool reduced,
    required Animation<Offset> enterSlide,
    required Animation<Offset> exitSlide,
  }) {
    final isCurrent = i == widget.index;
    final isExiting = i == _previousIndex && animating;
    final visible = isCurrent || isExiting;

    final Animation<double> opacity = !animating
        ? kAlwaysCompleteAnimation
        : isCurrent
        ? _enterOpacity
        : isExiting
        ? _exitOpacity
        : kAlwaysDismissedAnimation;

    final Animation<Offset> slide = !animating || reduced
        ? _zeroOffset
        : isCurrent
        ? enterSlide
        : isExiting
        ? exitSlide
        : _zeroOffset;

    final Animation<double> scale = !animating || reduced
        ? _unitScale
        : isCurrent
        ? _enterScale
        : _unitScale;

    return Offstage(
      key: ValueKey('dest-slot-$i'),
      offstage: !visible,
      child: TickerMode(
        enabled: visible,
        child: IgnorePointer(
          ignoring: !isCurrent,
          child: FadeTransition(
            opacity: opacity,
            child: SlideTransition(
              position: slide,
              child: ScaleTransition(
                scale: scale,
                child: RepaintBoundary(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Destination {
  const _Destination({
    required this.key,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final Key key;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class _DesktopRail extends StatelessWidget {
  const _DesktopRail({
    required this.index,
    required this.destinations,
    required this.onSelected,
  });

  static const double _itemHeight = 42.0;
  static const double _itemGap = 4.0;
  static const double _itemStride = _itemHeight + _itemGap;

  final int index;
  final List<_Destination> destinations;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final controller = context.watch<CalculatorController>();
    final slideDuration = AppMotion.of(context, AppMotion.normal);
    final totalHeight =
        destinations.length * _itemHeight +
        (destinations.length - 1).clamp(0, 99) * _itemGap;

    return Container(
      key: const Key('desktop-rail'),
      width: 232,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(right: BorderSide(color: colors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 20, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: BrandLogo(width: 146),
            ),
          ),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SectionLabel(l10n.appName),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              primary: false,
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: SizedBox(
                height: totalHeight,
                child: Stack(
                  children: [
                    AnimatedPositioned(
                      duration: slideDuration,
                      curve: Curves.easeOutCubic,
                      top: index * _itemStride,
                      left: 0,
                      right: 0,
                      height: _itemHeight,
                      child: RepaintBoundary(
                        child: IgnorePointer(
                          child: Container(
                            decoration: BoxDecoration(
                              color: colors.accentSoft,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: colors.accent.withValues(alpha: 0.28),
                              ),
                            ),
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 12),
                            child: Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: colors.accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        for (var i = 0; i < destinations.length; i++)
                          Padding(
                            padding: EdgeInsets.only(
                              bottom: i == destinations.length - 1
                                  ? 0
                                  : _itemGap,
                            ),
                            child: _RailItem(
                              key: destinations[i].key,
                              destination: destinations[i],
                              selected: i == index,
                              height: _itemHeight,
                              onTap: () => onSelected(i),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DataStateLine(status: controller.shellStatus, showLabel: true),
                const SizedBox(height: 8),
                Text(
                  l10n.versionLabel,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.textMuted,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.7,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RailItem extends StatefulWidget {
  const _RailItem({
    super.key,
    required this.destination,
    required this.selected,
    required this.height,
    required this.onTap,
  });

  final _Destination destination;
  final bool selected;
  final double height;
  final VoidCallback onTap;

  @override
  State<_RailItem> createState() => _RailItemState();
}

class _RailItemState extends State<_RailItem> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selected = widget.selected;
    final reduced = AppMotion.isReduced(context);
    final duration = AppMotion.of(context, AppMotion.fast);
    final foreground = selected
        ? colors.textPrimary
        : _hovered
        ? colors.textPrimary.withValues(alpha: 0.9)
        : colors.textSecondary;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _pressed && !reduced ? 0.975 : 1.0,
        duration: AppMotion.of(context, const Duration(milliseconds: 180)),
        curve: AppMotion.curve,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: !selected && _hovered
                ? colors.surfaceMuted
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: !selected && _hovered ? colors.border : Colors.transparent,
            ),
          ),
          child: SizedBox(
            height: widget.height,
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                onTap: widget.onTap,
                onTapDown: (_) => setState(() => _pressed = true),
                onTapUp: (_) => setState(() => _pressed = false),
                onTapCancel: () => setState(() => _pressed = false),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 24, 0),
                  child: Row(
                    children: [
                      AnimatedSwitcher(
                        duration: duration,
                        child: Icon(
                          selected
                              ? widget.destination.selectedIcon
                              : widget.destination.icon,
                          key: ValueKey(selected),
                          size: 18,
                          color: selected
                              ? colors.accent
                              : _hovered
                              ? colors.textSecondary
                              : colors.textMuted,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: AnimatedDefaultTextStyle(
                          duration: duration,
                          curve: AppMotion.curve,
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: foreground,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ) ??
                              TextStyle(color: foreground),
                          child: Text(
                            widget.destination.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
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

class _MobileBrandBar extends StatelessWidget {
  const _MobileBrandBar({
    required this.showModeSwitch,
    required this.mode,
    required this.onModeChanged,
  });

  final bool showModeSwitch;
  final CalculatorMode mode;
  final ValueChanged<CalculatorMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final controller = context.watch<CalculatorController>();
    final reduced = AppMotion.isReduced(context);
    final duration = AppMotion.of(context, AppMotion.normal);

    return Container(
      key: const Key('mobile-brand-bar'),
      height: 48,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final compact = width < 380;
          final showStatusText = !showModeSwitch || width >= 400;
          final logoWidth = showModeSwitch ? (compact ? 54.0 : 66.0) : 74.0;

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14),
            child: Row(
              children: [
                BrandLogo(width: logoWidth),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: duration,
                    switchInCurve: AppMotion.curve,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => reduced
                        ? FadeTransition(opacity: animation, child: child)
                        : FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              scale: Tween<double>(
                                begin: 0.94,
                                end: 1.0,
                              ).animate(animation),
                              child: child,
                            ),
                          ),
                    child: showModeSwitch
                        ? Padding(
                            key: const ValueKey('mode-switch-visible'),
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 8 : 12,
                            ),
                            child: Align(
                              alignment: Alignment.center,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: CalculatorModeSwitch(
                                  mode: mode,
                                  onChanged: onModeChanged,
                                  compact: compact,
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(
                            key: ValueKey('mode-switch-hidden'),
                          ),
                  ),
                ),
                _DataStateLine(
                  status: controller.shellStatus,
                  showLabel: showStatusText,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DataStateLine extends StatelessWidget {
  const _DataStateLine({required this.status, required this.showLabel});

  final RateOriginInfo status;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final (color, label) = status.isUnavailable
        ? (colors.danger, l10n.unavailable)
        : status.isCached
        ? (colors.warning, l10n.cached)
        : (colors.positive, l10n.live);

    return Tooltip(
      message: '$label · ${l10n.ratesTitle}',
      child: Semantics(
        label: '$label · ${l10n.ratesTitle}',
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StatusDot(color: color, size: showLabel ? 6 : 7),
              if (showLabel) ...[
                const SizedBox(width: 5),
                AnimatedSwitcher(
                  duration: AppMotion.of(context, AppMotion.fast),
                  child: Text(
                    label,
                    key: ValueKey(label),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.textMuted,
                      fontSize: 9.5,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileNavigation extends StatelessWidget {
  const _MobileNavigation({
    required this.index,
    required this.destinations,
    required this.onSelected,
  });

  final int index;
  final List<_Destination> destinations;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final count = destinations.length;
    final alignX = count <= 1 ? 0.0 : -1.0 + (2.0 * index / (count - 1));

    return Container(
      key: const Key('mobile-navigation'),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Stack(
            children: [
              Positioned(
                top: 6,
                left: 0,
                right: 0,
                height: 26,
                child: IgnorePointer(
                  child: AnimatedAlign(
                    duration: AppMotion.of(
                      context,
                      const Duration(milliseconds: 280),
                    ),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment(alignX, 0),
                    child: FractionallySizedBox(
                      widthFactor: 1 / count,
                      heightFactor: 1,
                      child: Center(
                        child: Container(
                          width: 42,
                          height: 26,
                          decoration: BoxDecoration(
                            color: colors.accentSoft,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: colors.accent.withValues(alpha: 0.24),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < destinations.length; i++)
                    Expanded(
                      child: _MobileNavItem(
                        key: destinations[i].key,
                        destination: destinations[i],
                        selected: i == index,
                        onTap: () => onSelected(i),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileNavItem extends StatefulWidget {
  const _MobileNavItem({
    super.key,
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_MobileNavItem> createState() => _MobileNavItemState();
}

class _MobileNavItemState extends State<_MobileNavItem> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selected = widget.selected;
    final reduced = AppMotion.isReduced(context);
    final duration = AppMotion.of(context, AppMotion.fast);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: AnimatedScale(
            scale: _pressed && !reduced ? 0.92 : 1.0,
            duration: AppMotion.of(context, const Duration(milliseconds: 180)),
            curve: AppMotion.curve,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 42,
                  height: 26,
                  child: Center(
                    child: AnimatedScale(
                      scale: selected && !reduced ? 1.08 : 1.0,
                      duration: duration,
                      curve: AppMotion.curve,
                      child: Icon(
                        selected
                            ? widget.destination.selectedIcon
                            : widget.destination.icon,
                        size: 18,
                        color: selected ? colors.accent : colors.textMuted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: AnimatedDefaultTextStyle(
                    duration: duration,
                    curve: AppMotion.curve,
                    style:
                        Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: selected
                              ? colors.textPrimary
                              : colors.textMuted,
                          fontSize: 9,
                          letterSpacing: 0.15,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ) ??
                        TextStyle(
                          color: selected
                              ? colors.textPrimary
                              : colors.textMuted,
                          fontSize: 9,
                        ),
                    child: Text(
                      widget.destination.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduced = AppMotion.isReduced(context);
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: reduced ? 1.0 : 0.0, end: 1.0),
        duration: AppMotion.of(context, AppMotion.emphasis),
        curve: AppMotion.curve,
        builder: (context, value, child) => Opacity(
          opacity: value,
          child: Transform.scale(scale: 0.96 + (0.04 * value), child: child),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandLogo(width: 220),
            const SizedBox(height: 24),
            SizedBox(
              width: 120,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  minHeight: 2,
                  color: colors.accent,
                  backgroundColor: colors.surfaceRaised,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
