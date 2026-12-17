import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme.dart';

class AuroraBackground extends StatelessWidget {
  final Color c1, c2;
  final Widget child;
  const AuroraBackground(
      {super.key, required this.c1, required this.c2, required this.child});

  Widget _blob(Color c, double s) => IgnorePointer(
        child: Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
                colors: [c.withOpacity(0.30), c.withOpacity(0.0)]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0A1226), AppColors.bg, Color(0xFF04060B)],
              ),
            ),
          ),
        ),
        Positioned(top: -120, left: -90, child: _blob(c1, 340)),
        Positioned(bottom: -150, right: -110, child: _blob(c2, 380)),
        Positioned.fill(child: child),
      ],
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? border;
  final Gradient? gradient;
  final VoidCallback? onTap;
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.radius = 22,
    this.border,
    this.gradient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: br,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Material(
          color: Colors.white.withOpacity(0.05),
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: br,
                border: Border.all(
                    color: (border ?? Colors.white).withOpacity(0.18)),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class ProBadge extends StatelessWidget {
  const ProBadge({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [AppColors.gold, Color(0xFFFF9F1C)]),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text('PRO',
          style: TextStyle(
              fontSize: 9, fontWeight: FontWeight.bold, color: Colors.black)),
    );
  }
}
