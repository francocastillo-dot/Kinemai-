import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = 24, this.color});
  final Widget child;
  final double padding;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: color ?? kCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: kBorder),
        ),
        child: child,
      );
}

class BigButton extends StatelessWidget {
  const BigButton({super.key, required this.label, this.onPressed, this.icon, this.outlined = false});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
        Flexible(
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tBodyBold.copyWith(
                  color: outlined ? kMint : const Color(0xFF05241A))),
        ),
      ],
    );
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(28));
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: outlined
          ? OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                  shape: shape, side: BorderSide(color: kMint.withAlpha(120))),
              child: child)
          : FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                  backgroundColor: kMint,
                  disabledBackgroundColor: kCard2,
                  shape: shape),
              child: child),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.accent = false});
  final String text;
  final bool accent;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: accent ? kMint.withAlpha(36) : kCard2,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(text, style: tCaption.copyWith(color: accent ? kMint : null)),
      );
}

class Labeled extends StatelessWidget {
  const Labeled(this.label, this.child, {super.key});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: tCaption),
          const SizedBox(height: 8),
          child,
        ],
      );
}

/// Anillo de preparacion con un suave brillo menta.
class Ring extends StatelessWidget {
  const Ring({super.key, required this.value, required this.child, this.size = 176});
  final double value; // 0..1
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _RingPainter(value), child: Center(child: child)),
      );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v);
  final double v;

  @override
  void paint(Canvas c, Size s) {
    final r = Rect.fromLTWH(12, 12, s.width - 24, s.height - 24);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..color = const Color(0x14FFFFFF);
    c.drawArc(r, 0, math.pi * 2, false, track);
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..color = kMint.withAlpha(90)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..color = kMint;
    final sweep = math.pi * 2 * v.clamp(0.0, 1.0);
    c.drawArc(r, -math.pi / 2, sweep, false, glow);
    c.drawArc(r, -math.pi / 2, sweep, false, arc);
  }

  @override
  bool shouldRepaint(covariant _RingPainter o) => o.v != v;
}

void toast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(msg, style: tBody.copyWith(color: kInk)),
      backgroundColor: kCard2,
      behavior: SnackBarBehavior.floating,
    ));
}
