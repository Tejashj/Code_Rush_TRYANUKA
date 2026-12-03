import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

/// Botanical Claymorphism design primitives anchored on [ChiguruTheme].
///
/// Clay surfaces combine:
/// 1. Generous pillowy border radii (20-28 px).
/// 2. Soft convex surface gradient + top-left inner specular highlight rim.
/// 3. Diffused multi-layered outer drop shadow for tactile 3D depth.
abstract final class ChiguruClay {
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color surfaceColor(BuildContext context, {Color? tint}) {
    final dark = isDark(context);
    final base = dark ? ChiguruTheme.cardDark : ChiguruTheme.cardLight;
    if (tint == null) return base;
    return Color.alphaBlend(
      tint.withValues(alpha: dark ? 0.14 : 0.08),
      base,
    );
  }

  static BoxDecoration cardDecoration(
    BuildContext context, {
    double radius = 24,
    Color? tint,
    RiskSeverity? severity,
    bool elevated = true,
  }) {
    final dark = isDark(context);
    final effectiveTint =
        severity != null ? ChiguruTheme.colorForSeverity(severity) : tint;
    final fill = surfaceColor(context, tint: effectiveTint);
    final topColor = Color.alphaBlend(
      Colors.white.withValues(alpha: dark ? 0.06 : 0.65),
      fill,
    );
    final bottomColor = Color.alphaBlend(
      (effectiveTint ?? ChiguruTheme.emeraldPrimary)
          .withValues(alpha: dark ? 0.08 : 0.03),
      fill,
    );

    final borderColor = effectiveTint != null
        ? effectiveTint.withValues(alpha: dark ? 0.45 : 0.34)
        : (dark
            ? Colors.white.withValues(alpha: 0.08)
            : ChiguruTheme.borderLight.withValues(alpha: 0.95));

    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [topColor, bottomColor],
      ),
      border: Border.all(color: borderColor, width: 1.5),
      boxShadow: elevated
          ? [
              BoxShadow(
                color: (effectiveTint ?? ChiguruTheme.inkPrimary).withValues(
                  alpha: dark ? 0.42 : 0.10,
                ),
                blurRadius: 22,
                spreadRadius: -4,
                offset: const Offset(0, 10),
              ),
              if (!dark)
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.95),
                  blurRadius: 12,
                  spreadRadius: -2,
                  offset: const Offset(-4, -4),
                ),
            ]
          : null,
    );
  }

  static BoxDecoration insetWellDecoration(
    BuildContext context, {
    double radius = 16,
    Color? tint,
  }) {
    final dark = isDark(context);
    final base = dark ? ChiguruTheme.surfaceDark : ChiguruTheme.surfaceLight;
    final fill = tint != null
        ? Color.alphaBlend(tint.withValues(alpha: dark ? 0.18 : 0.12), base)
        : base;
    return BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: dark
            ? ChiguruTheme.borderDark
            : ChiguruTheme.borderLight.withValues(alpha: 0.8),
        width: 1.2,
      ),
    );
  }
}

/// Tactile pillowy clay container with optional press animation and severity tint.
class ChiguruClayCard extends StatefulWidget {
  const ChiguruClayCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin,
    this.radius = 24,
    this.tint,
    this.severity,
    this.onTap,
    this.elevated = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final Color? tint;
  final RiskSeverity? severity;
  final VoidCallback? onTap;
  final bool elevated;

  @override
  State<ChiguruClayCard> createState() => _ChiguruClayCardState();
}

class _ChiguruClayCardState extends State<ChiguruClayCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final decoration = ChiguruClay.cardDecoration(
      context,
      radius: widget.radius,
      tint: widget.tint,
      severity: widget.severity,
      elevated: widget.elevated,
    );

    final content = AnimatedScale(
      scale: _pressed ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Container(
        margin: widget.margin,
        decoration: decoration,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(widget.radius),
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: widget.onTap != null
                ? (v) => setState(() => _pressed = v)
                : null,
            borderRadius: BorderRadius.circular(widget.radius),
            child: Padding(
              padding: widget.padding,
              child: widget.child,
            ),
          ),
        ),
      ),
    );

    return content;
  }
}

/// Pillowy 3D clay action button with colored outer glow.
class ChiguruClayButton extends StatefulWidget {
  const ChiguruClayButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = ChiguruTheme.emeraldPrimary,
    this.foregroundColor = Colors.white,
    this.radius = 18,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color foregroundColor;
  final double radius;
  final EdgeInsetsGeometry padding;
  final bool expanded;

  @override
  State<ChiguruClayButton> createState() => _ChiguruClayButtonState();
}

class _ChiguruClayButtonState extends State<ChiguruClayButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final bg = enabled ? widget.color : widget.color.withValues(alpha: 0.45);
    final top = Color.alphaBlend(Colors.white.withValues(alpha: 0.18), bg);

    final button = AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 110),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [top, bg],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.28),
            width: 1.2,
          ),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: bg.withValues(alpha: 0.32),
                    blurRadius: 16,
                    spreadRadius: -3,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(widget.radius),
          child: InkWell(
            onTap: widget.onPressed,
            onHighlightChanged:
                enabled ? (v) => setState(() => _pressed = v) : null,
            borderRadius: BorderRadius.circular(widget.radius),
            child: Padding(
              padding: widget.padding,
              child: Row(
                mainAxisSize:
                    widget.expanded ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 19, color: widget.foregroundColor),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: widget.foregroundColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return widget.expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Ambient botanical clay scaffold shared across Mother/ASHA screens.
class ChiguruClayScaffold extends StatelessWidget {
  const ChiguruClayScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.extendBody = false,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final bool extendBody;

  @override
  Widget build(BuildContext context) {
    final dark = ChiguruClay.isDark(context);
    final base = dark ? ChiguruTheme.surfaceDark : ChiguruTheme.surfaceLight;

    return Scaffold(
      backgroundColor: base,
      extendBody: extendBody,
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.85, -0.9),
                  radius: 1.35,
                  colors: [
                    ChiguruTheme.emeraldPrimary
                        .withValues(alpha: dark ? 0.14 : 0.06),
                    base,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.95, 0.85),
                  radius: 1.25,
                  colors: [
                    ChiguruTheme.terracottaAccent
                        .withValues(alpha: dark ? 0.10 : 0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          body,
        ],
      ),
    );
  }
}

/// Compact clay stat tile for vitals, gestational metrics, and cohort counts.
class ChiguruClayStatTile extends StatelessWidget {
  const ChiguruClayStatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.tint,
    this.severity,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? tint;
  final RiskSeverity? severity;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dark = ChiguruClay.isDark(context);
    final accent = severity != null
        ? ChiguruTheme.colorForSeverity(severity!)
        : (tint ?? ChiguruTheme.emeraldPrimary);

    return ChiguruClayCard(
      padding: const EdgeInsets.all(14),
      radius: 20,
      tint: tint,
      severity: severity,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: ChiguruClay.insetWellDecoration(
              context,
              radius: 12,
              tint: accent,
            ),
            child: Icon(icon, size: 18, color: accent),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: dark ? Colors.white : ChiguruTheme.inkPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: dark
                  ? Colors.white.withValues(alpha: 0.7)
                  : ChiguruTheme.inkSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Consistent section header with optional pill action.
class ChiguruClaySectionHeader extends StatelessWidget {
  const ChiguruClaySectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final dark = ChiguruClay.isDark(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: dark ? Colors.white : ChiguruTheme.inkPrimary,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: dark
                        ? Colors.white.withValues(alpha: 0.68)
                        : ChiguruTheme.inkSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel!,
              style: const TextStyle(
                color: ChiguruTheme.emeraldPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}
