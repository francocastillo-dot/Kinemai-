import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../core/names.dart';
import '../core/pose.dart';
import 'theme.dart';
import 'widgets.dart';

/// Resumen de una serie analizada con la camara.
class MetricsRows extends StatelessWidget {
  const MetricsRows(this.m, {super.key, this.drop});
  final SetMetrics m;
  final double? drop;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final v = m.valgusDeg;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          Pill('${l.bestLabel} ${m.best.round()} cm', accent: true),
          if (m.contactS != null)
            Pill('${l.contactS}: ${m.contactS!.toStringAsFixed(2)}'),
          if (v != null) Pill('${l.valgusLabel}: ${math.max(0, v).round()}°'),
          if (m.symmetryPct != null)
            Pill('${l.symmetryLabel}: ${m.symmetryPct!.round()}%'),
          if (drop != null && drop! > 0)
            Pill('${l.fatigueLabel}: ${drop!.round()}%'),
        ]),
        if (v != null) ...[
          const SizedBox(height: 8),
          Text(v > 10 ? l.valgusAlert : l.valgusOk, style: tCaption),
        ],
      ],
    );
  }
}

/// Vista previa pequena de la camara.
class MiniPreview extends StatelessWidget {
  const MiniPreview(this.cam, {super.key});
  final PoseCam cam;

  @override
  Widget build(BuildContext context) {
    final c = cam.ctrl;
    if (c == null) return const SizedBox.shrink();
    final ps = c.value.previewSize ?? const Size(640, 480);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 96,
        height: 128,
        child: FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: ps.height,
            height: ps.width,
            child: CameraPreview(c),
          ),
        ),
      ),
    );
  }
}
