import 'package:flutter/material.dart';

/// Shared motion timings, curves, and accessibility helpers for Birimm.
///
/// Every transition uses Flutter's built-in animation primitives with smooth,
/// noticeable 240–350 ms timings (`Curves.easeOutQuart` /
/// `Curves.easeInOutCubicEmphasized`). When [MediaQuery.disableAnimationsOf]
/// is true, spatial movement (slides/scales) is reduced while gentle fades and
/// color transitions stay soft instead of snapping harshly.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 240);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration emphasis = Duration(milliseconds: 350);
  static const Duration reducedDuration = Duration(milliseconds: 140);

  static const Curve curve = Curves.easeOutQuart;
  static const Curve emphasizedCurve = Curves.easeInOutCubicEmphasized;

  static bool isReduced(BuildContext context) {
    return MediaQuery.disableAnimationsOf(context);
  }

  /// Returns the full duration normally, or a calm shortened fade duration
  /// when reduced motion is active (never killing transitions to harsh snaps).
  static Duration of(BuildContext context, [Duration base = normal]) {
    return isReduced(context) ? reducedDuration : base;
  }

  static AnimationStyle sheetAnimationStyle(BuildContext context) {
    if (isReduced(context)) {
      return const AnimationStyle(
        duration: reducedDuration,
        reverseDuration: reducedDuration,
        curve: Curves.easeOut,
        reverseCurve: Curves.easeIn,
      );
    }
    return const AnimationStyle(
      duration: emphasis,
      reverseDuration: fast,
      curve: curve,
      reverseCurve: Curves.easeInCubic,
    );
  }
}

/// Presents a dialog with a crisp fade, subtle lift, and gentle scale
/// transition while reducing spatial travel under reduced motion.
Future<T?> showSmoothDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final reduced = AppMotion.isReduced(context);
  final barrierLabel = MaterialLocalizations.of(context)
      .modalBarrierDismissLabel;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    barrierColor: Colors.black.withValues(alpha: 0.62),
    transitionDuration: reduced ? AppMotion.reducedDuration : AppMotion.normal,
    pageBuilder: (dialogContext, _, _) => builder(dialogContext),
    transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
      final isReduced = reduced || AppMotion.isReduced(dialogContext);
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.curve,
        reverseCurve: Curves.easeInCubic,
      );
      if (isReduced) {
        return FadeTransition(opacity: curved, child: child);
      }
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curved),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}

/// Smoothly cross-fades the entire interface whenever [localeKey] changes
/// without unmounting the shell or resetting navigation/scroll state.
class LocaleTransition extends StatefulWidget {
  const LocaleTransition({
    super.key,
    required this.localeKey,
    required this.child,
  });

  final String localeKey;
  final Widget child;

  @override
  State<LocaleTransition> createState() => _LocaleTransitionState();
}

class _LocaleTransitionState extends State<LocaleTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      value: 1,
    );
    _opacity = Tween<double>(
      begin: 0.18,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: AppMotion.curve));
  }

  @override
  void didUpdateWidget(LocaleTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.localeKey != widget.localeKey) {
      _controller.duration = AppMotion.of(
        context,
        const Duration(milliseconds: 250),
      );
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _opacity, child: widget.child);
  }
}

/// Interactive wrapper providing tactile press scaling and smooth desktop hover
/// surface/border transitions without fighting [AnimatedTheme] color lerping.
class InteractiveSurface extends StatefulWidget {
  const InteractiveSurface({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.inkKey,
    this.borderRadius = const BorderRadius.all(Radius.circular(11)),
    this.color = Colors.transparent,
    this.hoverColor,
    this.borderColor,
    this.hoverBorderColor,
    this.borderWidth = 1,
    this.pressScale = 0.97,
    this.padding,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Key? inkKey;
  final BorderRadius borderRadius;
  final Color color;
  final Color? hoverColor;
  final Color? borderColor;
  final Color? hoverBorderColor;
  final double borderWidth;
  final double pressScale;
  final EdgeInsetsGeometry? padding;

  @override
  State<InteractiveSurface> createState() => _InteractiveSurfaceState();
}

class _InteractiveSurfaceState extends State<InteractiveSurface> {
  bool _hovered = false;
  bool _pressed = false;

  bool get _enabled => widget.onTap != null || widget.onLongPress != null;

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.isReduced(context);
    final duration = AppMotion.of(context, const Duration(milliseconds: 200));
    final activeBorder = _hovered && _enabled
        ? (widget.hoverBorderColor ?? widget.borderColor)
        : widget.borderColor;
    final activeColor = _hovered && _enabled
        ? (widget.hoverColor ?? widget.color)
        : widget.color;

    Widget content = widget.child;
    if (widget.padding != null) {
      content = Padding(padding: widget.padding!, child: content);
    }

    return MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      cursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
      child: AnimatedScale(
        scale: _pressed && _enabled && !reduced ? widget.pressScale : 1.0,
        duration: duration,
        curve: AppMotion.curve,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: activeColor,
            borderRadius: widget.borderRadius,
            border: activeBorder != null
                ? Border.all(color: activeBorder, width: widget.borderWidth)
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: widget.borderRadius,
            child: InkWell(
              key: widget.inkKey,
              onTap: widget.onTap,
              onLongPress: widget.onLongPress,
              onTapDown: _enabled ? (_) => _setPressed(true) : null,
              onTapUp: _enabled ? (_) => _setPressed(false) : null,
              onTapCancel: _enabled ? () => _setPressed(false) : null,
              borderRadius: widget.borderRadius,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// Smoothly animates opacity, vertical slide, and subtle scale whenever [text]
/// updates while keeping a single [Text] node in the tree.
class AnimatedValueText extends StatefulWidget {
  const AnimatedValueText({
    super.key,
    required this.text,
    this.textKey,
    this.style,
    this.maxLines = 1,
    this.overflow,
    this.textAlign,
    this.scaleAlignment = Alignment.centerRight,
  });

  final String text;
  final Key? textKey;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final Alignment scaleAlignment;

  @override
  State<AnimatedValueText> createState() => _AnimatedValueTextState();
}

class _AnimatedValueTextState extends State<AnimatedValueText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.fast,
      value: 1,
    );
    final curved = CurvedAnimation(parent: _controller, curve: AppMotion.curve);
    _opacity = Tween<double>(begin: 0.28, end: 1.0).animate(curved);
    _scale = Tween<double>(begin: 0.965, end: 1.0).animate(curved);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(curved);
  }

  @override
  void didUpdateWidget(AnimatedValueText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _controller.duration = AppMotion.of(context, AppMotion.fast);
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textWidget = Text(
      widget.text,
      key: widget.textKey,
      maxLines: widget.maxLines,
      overflow: widget.overflow,
      textAlign: widget.textAlign,
      style: widget.style,
    );
    if (AppMotion.isReduced(context)) {
      return FadeTransition(opacity: _opacity, child: textWidget);
    }
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: ScaleTransition(
          scale: _scale,
          alignment: widget.scaleAlignment,
          child: textWidget,
        ),
      ),
    );
  }
}

/// Smoothly animates a star toggle icon with scale and fade transitions.
class AnimatedStarIcon extends StatelessWidget {
  const AnimatedStarIcon({
    super.key,
    required this.favorite,
    required this.activeColor,
    required this.inactiveColor,
    this.size = 18,
  });

  final bool favorite;
  final Color activeColor;
  final Color inactiveColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.isReduced(context);
    final duration = AppMotion.of(context, AppMotion.fast);
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: AppMotion.curve,
      switchOutCurve: AppMotion.curve,
      transitionBuilder: (child, animation) => reduced
          ? FadeTransition(opacity: animation, child: child)
          : FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.68, end: 1.0).animate(animation),
                child: child,
              ),
            ),
      child: Icon(
        favorite ? Icons.star_rounded : Icons.star_border_rounded,
        key: ValueKey(favorite),
        size: size,
        color: favorite ? activeColor : inactiveColor,
      ),
    );
  }
}

/// Smooth fade + gentle upward slide transition between loading, empty,
/// error, filter/sort, and populated content states.
class AnimatedStateSwitcher extends StatelessWidget {
  const AnimatedStateSwitcher({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 260),
    this.slideOffset = const Offset(0, 0.03),
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final Duration duration;
  final Offset slideOffset;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.isReduced(context);
    return AnimatedSwitcher(
      duration: AppMotion.of(context, duration),
      switchInCurve: AppMotion.curve,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: alignment,
          children: [...previousChildren, ?currentChild],
        );
      },
      transitionBuilder: (child, animation) {
        if (reduced) {
          return FadeTransition(opacity: animation, child: child);
        }
        final slide = Tween<Offset>(
          begin: slideOffset,
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: AppMotion.curve));
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
      child: child,
    );
  }
}

/// Expands and fades an optional child (such as a notice banner or inline error)
/// smoothly without abrupt layout jumps.
class AnimatedBannerSlot extends StatelessWidget {
  const AnimatedBannerSlot({
    super.key,
    required this.visible,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final bool visible;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.of(context, const Duration(milliseconds: 260));
    return AnimatedSize(
      duration: duration,
      curve: AppMotion.curve,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: AppMotion.curve,
        switchOutCurve: Curves.easeInCubic,
        child: visible
            ? Padding(
                key: const ValueKey('visible'),
                padding: padding,
                child: child,
              )
            : const SizedBox.shrink(key: ValueKey('hidden')),
      ),
    );
  }
}
