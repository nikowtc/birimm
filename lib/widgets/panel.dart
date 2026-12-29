import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'motion.dart';

/// A flat, warm surface. Unlike the old card treatment it has no glow or
/// shadow: separation comes from a single hairline border.
///
/// Uses [Container] rather than [AnimatedContainer] so [MaterialApp]'s
/// 350 ms [AnimatedTheme] (`AppColors.lerp`) drives dark/light transitions
/// smoothly in lockstep across every panel and border.
class AppPanel extends StatelessWidget {
  const AppPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
    this.borderColor,
    this.radius = 16,
    this.clipBehavior = Clip.none,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      clipBehavior: clipBehavior,
      decoration: BoxDecoration(
        color: color ?? colors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? colors.border),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.eyebrow,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final String? eyebrow;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasSubtitle = subtitle != null && subtitle!.trim().isNotEmpty;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (eyebrow != null) ...[
                Text(
                  eyebrow!.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: colors.textMuted, letterSpacing: 1.7),
                ),
                const SizedBox(height: 7),
              ],
              Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.8,
                ),
              ),
              if (hasSubtitle) ...[
                const SizedBox(height: 5),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.textSecondary, height: 1.45),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 16), trailing!],
      ],
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: colors.textMuted, letterSpacing: 1.45),
    );
    if (trailing == null) return label;
    return Row(
      children: [
        Expanded(child: label),
        trailing!,
      ],
    );
  }
}

class SoftChip extends StatelessWidget {
  const SoftChip({
    super.key,
    required this.label,
    this.color,
    this.background,
    this.icon,
  });

  final String label;
  final Color? color;
  final Color? background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = color ?? colors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background ?? colors.surfaceMuted,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: foreground.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: foreground,
                letterSpacing: 0.45,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum NoticeTone { neutral, positive, warning, danger }

class NoticeBanner extends StatelessWidget {
  const NoticeBanner({
    super.key,
    required this.message,
    this.icon = Icons.info_outline_rounded,
    this.tone = NoticeTone.neutral,
    this.detail,
    this.action,
  });

  final String message;
  final IconData icon;
  final NoticeTone tone;
  final String? detail;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (foreground, background) = switch (tone) {
      NoticeTone.neutral => (colors.textSecondary, colors.surfaceMuted),
      NoticeTone.positive => (colors.positive, colors.positiveSoft),
      NoticeTone.warning => (colors.warning, colors.warningSoft),
      NoticeTone.danger => (colors.danger, colors.dangerSoft),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: foreground.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: foreground),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: foreground, height: 1.35),
                ),
                if (detail != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    detail!,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                      height: 1.3,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (action != null) ...[const SizedBox(width: 8), action!],
        ],
      ),
    );
  }
}

class EmptyStatePanel extends StatelessWidget {
  const EmptyStatePanel({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppPanel(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colors.surfaceMuted,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: colors.border),
            ),
            child: Icon(icon, size: 20, color: colors.textMuted),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: 5),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(
              body,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.textMuted, height: 1.45),
            ),
          ),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}

class StatusDot extends StatelessWidget {
  const StatusDot({super.key, required this.color, this.size = 7});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class SplitBar extends StatelessWidget {
  const SplitBar({
    super.key,
    required this.left,
    required this.right,
    this.padding = const EdgeInsets.symmetric(vertical: 9),
  });

  final Widget left;
  final Widget right;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(child: left),
          const SizedBox(width: 12),
          right,
        ],
      ),
    );
  }
}

TextStyle tabularFigures(TextStyle? style) {
  return (style ?? const TextStyle()).copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// Small label/value pair used across market and history details.
class FactPair extends StatelessWidget {
  const FactPair({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.alignment = CrossAxisAlignment.start,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: colors.textMuted,
            letterSpacing: 0.9,
            fontSize: 9,
          ),
        ),
        const SizedBox(height: 3),
        AnimatedValueText(
          text: value,
          scaleAlignment: alignment == CrossAxisAlignment.end
              ? Alignment.centerRight
              : Alignment.centerLeft,
          style: tabularFigures(
            Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: valueColor ?? colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Segmented control with a smooth sliding selection capsule for compact
/// option groups (2–3 items) and a wrapping 2D sliding-pill layout for larger
/// option sets (such as the 8-language selector) so options never clip.
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.values,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.icons,
    this.itemKeys,
    this.compact = false,
  });

  final List<T> values;
  final List<String> labels;
  final List<IconData>? icons;
  final List<Key?>? itemKeys;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final useLinearSlidingPill = values.length >= 2 && values.length <= 3;

    if (useLinearSlidingPill) {
      final selectedIndex = values
          .indexOf(selected)
          .clamp(0, values.length - 1);
      final alignX = values.length == 1
          ? 0.0
          : -1.0 + (2.0 * selectedIndex / (values.length - 1));
      final duration = AppMotion.of(context, const Duration(milliseconds: 280));

      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: colors.surfaceMuted,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: colors.border),
          ),
          child: IntrinsicWidth(
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedAlign(
                    duration: duration,
                    curve: AppMotion.curve,
                    alignment: Alignment(alignX, 0),
                    child: FractionallySizedBox(
                      widthFactor: 1 / values.length,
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
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var index = 0; index < values.length; index++)
                      Expanded(
                        child: _SegmentOption(
                          key: itemKeys != null ? itemKeys![index] : null,
                          label: labels[index],
                          icon: icons != null ? icons![index] : null,
                          selected: values[index] == selected,
                          compact: compact,
                          drawOwnBackground: false,
                          onTap: () => onChanged(values[index]),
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

    return _WrappingSlidingSegmentedControl<T>(
      values: values,
      labels: labels,
      icons: icons,
      itemKeys: itemKeys,
      selected: selected,
      compact: compact,
      onChanged: onChanged,
    );
  }
}

/// Multi-row wrapping segmented control with a live-measured [AnimatedPositioned]
/// capsule that glides cleanly across items and wrapped rows with zero clipping.
class _WrappingSlidingSegmentedControl<T> extends StatefulWidget {
  const _WrappingSlidingSegmentedControl({
    required this.values,
    required this.labels,
    required this.selected,
    required this.onChanged,
    required this.compact,
    this.icons,
    this.itemKeys,
  });

  final List<T> values;
  final List<String> labels;
  final List<IconData>? icons;
  final List<Key?>? itemKeys;
  final T selected;
  final bool compact;
  final ValueChanged<T> onChanged;

  @override
  State<_WrappingSlidingSegmentedControl<T>> createState() =>
      _WrappingSlidingSegmentedControlState<T>();
}

class _WrappingSlidingSegmentedControlState<T>
    extends State<_WrappingSlidingSegmentedControl<T>> {
  final GlobalKey _stackKey = GlobalKey();
  late List<GlobalKey> _optionKeys;
  Rect? _pillRect;
  double? _lastWidth;

  @override
  void initState() {
    super.initState();
    _optionKeys = [for (var i = 0; i < widget.values.length; i++) GlobalKey()];
    _scheduleMeasure();
  }

  @override
  void didUpdateWidget(_WrappingSlidingSegmentedControl<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.values.length != widget.values.length) {
      _optionKeys = [
        for (var i = 0; i < widget.values.length; i++) GlobalKey(),
      ];
      _pillRect = null;
    }
    if (oldWidget.selected != widget.selected ||
        oldWidget.values.length != widget.values.length) {
      _scheduleMeasure();
    }
  }

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final selectedIndex = widget.values.indexOf(widget.selected);
      if (selectedIndex < 0 || selectedIndex >= _optionKeys.length) return;
      final stackBox =
          _stackKey.currentContext?.findRenderObject() as RenderBox?;
      final itemBox =
          _optionKeys[selectedIndex].currentContext?.findRenderObject()
              as RenderBox?;
      if (stackBox == null ||
          itemBox == null ||
          !stackBox.attached ||
          !itemBox.attached) {
        return;
      }
      final topLeft = itemBox.localToGlobal(Offset.zero, ancestor: stackBox);
      final nextRect = topLeft & itemBox.size;
      if (_pillRect != nextRect) {
        setState(() => _pillRect = nextRect);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final duration = AppMotion.of(context, const Duration(milliseconds: 280));

    return LayoutBuilder(
      builder: (context, constraints) {
        if (_lastWidth != constraints.maxWidth) {
          _lastWidth = constraints.maxWidth;
          _scheduleMeasure();
        }
        return Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: colors.surfaceMuted,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: colors.border),
          ),
          child: Stack(
            key: _stackKey,
            children: [
              if (_pillRect != null)
                AnimatedPositioned(
                  duration: duration,
                  curve: AppMotion.curve,
                  left: _pillRect!.left,
                  top: _pillRect!.top,
                  width: _pillRect!.width,
                  height: _pillRect!.height,
                  child: IgnorePointer(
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
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (var index = 0; index < widget.values.length; index++)
                    KeyedSubtree(
                      key: _optionKeys[index],
                      child: _SegmentOption(
                        key: widget.itemKeys != null
                            ? widget.itemKeys![index]
                            : null,
                        label: widget.labels[index],
                        icon: widget.icons != null
                            ? widget.icons![index]
                            : null,
                        selected: widget.values[index] == widget.selected,
                        compact: widget.compact,
                        drawOwnBackground: _pillRect == null,
                        onTap: () => widget.onChanged(widget.values[index]),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SegmentOption extends StatefulWidget {
  const _SegmentOption({
    super.key,
    required this.label,
    required this.selected,
    required this.compact,
    required this.drawOwnBackground,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final bool compact;
  final bool drawOwnBackground;
  final VoidCallback onTap;

  @override
  State<_SegmentOption> createState() => _SegmentOptionState();
}

class _SegmentOptionState extends State<_SegmentOption> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduced = AppMotion.isReduced(context);
    final duration = AppMotion.of(context, AppMotion.fast);

    final background = widget.drawOwnBackground
        ? (widget.selected
              ? colors.surfaceRaised
              : _hovered
              ? colors.surface.withValues(alpha: 0.65)
              : Colors.transparent)
        : (!_hovered || widget.selected
              ? Colors.transparent
              : colors.surface.withValues(alpha: 0.42));

    final borderColor = widget.drawOwnBackground && widget.selected
        ? colors.borderStrong.withValues(alpha: 0.85)
        : Colors.transparent;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _pressed && !reduced ? 0.95 : 1.0,
        duration: AppMotion.of(context, const Duration(milliseconds: 180)),
        curve: AppMotion.curve,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: borderColor),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            child: InkWell(
              onTap: widget.onTap,
              onTapDown: (_) => setState(() => _pressed = true),
              onTapUp: (_) => setState(() => _pressed = false),
              onTapCancel: () => setState(() => _pressed = false),
              borderRadius: BorderRadius.circular(7),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.compact ? 11 : 13,
                  vertical: widget.compact ? 6 : 7,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(
                        widget.icon,
                        size: 14,
                        color: widget.selected
                            ? colors.textPrimary
                            : colors.textMuted,
                      ),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: AnimatedDefaultTextStyle(
                        duration: duration,
                        curve: AppMotion.curve,
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: widget.selected
                                  ? colors.textPrimary
                                  : colors.textMuted,
                              fontWeight: widget.selected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ) ??
                            TextStyle(
                              color: widget.selected
                                  ? colors.textPrimary
                                  : colors.textMuted,
                            ),
                        child: Text(
                          widget.label,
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
    );
  }
}
