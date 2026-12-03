import 'package:chiguru_app_interface/core/widgets/chiguru_clay_kit.dart';
import 'package:flutter/material.dart';

/// Claymorphism card wrapper preserving the legacy [GlassCard] API so all
/// existing callers receive the unified Chiguru Claymorphism look.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double blur;
  final Color baseColor;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20.0),
    this.blur = 15.0,
    this.baseColor = const Color(0x1AFFFFFF),
  });

  @override
  Widget build(BuildContext context) {
    return ChiguruClayCard(
      padding: padding,
      radius: 24,
      child: child,
    );
  }
}
