import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/exercises.dart';
import 'theme.dart';

class _P {
  double lean = 0, hL = 0, hR = 0, kL = 0, kR = 0;
  double sL = 0, sR = 0, eL = 0, eR = 0, dy = 0;
}

_P poseFor(Move m, double t) {
  final p = _P();
  final s = math.sin(t * 2 * math.pi);
  final u = (1 - math.cos(t * 2 * math.pi)) / 2;
  switch (m) {
    case Move.idle:
      p.sL = 6 + 4 * s;
      p.sR = p.sL;
      p.lean = 2 * s;
      break;
    case Move.march:
      p.hL = 55 * math.max(0, s);
      p.kL = 85 * math.max(0, s);
      p.hR = 55 * math.max(0, -s);
      p.kR = 85 * math.max(0, -s);
      p.sL = -35 * s;
      p.sR = 35 * s;
      p.eL = 45;
      p.eR = 45;
      break;
    case Move.squat:
      p.hL = p.hR = 75 * u;
      p.kL = p.kR = 105 * u;
      p.lean = 35 * u;
      p.sL = p.sR = 85 * u;
      break;
    case Move.hop:
      p.dy = 18 * u;
      p.kL = p.kR = 25 * (1 - u);
      p.sL = p.sR = 25 * u;
      break;
    case Move.jump:
      final c = t < .35 ? t / .35 : (t < .5 ? 1 - (t - .35) / .15 : 0.0);
      final a = (t >= .5 && t < .9) ? math.sin((t - .5) / .4 * math.pi) : 0.0;
      p.hL = p.hR = 70 * c + 15 * a;
      p.kL = p.kR = 100 * c + 35 * a;
      p.lean = 30 * c;
      p.sL = p.sR = -45 * c + 160 * a;
      p.dy = 70 * a;
      break;
    case Move.push:
      p.lean = 65 + 12 * u;
      p.hL = p.hR = -p.lean;
      p.eL = p.eR = -60 * u;
      break;
    case Move.pull:
      p.lean = 50;
      p.hL = p.hR = 25;
      p.kL = p.kR = 40;
      p.sL = p.sR = 10 - 60 * u;
      p.eL = p.eR = 50 * u;
      break;
    case Move.press:
      p.kL = p.kR = 10;
      p.sL = p.sR = 90 + 90 * u;
      p.eL = p.eR = 90 * (1 - u);
      break;
    case Move.stretch:
      p.lean = 20 * u;
      p.sL = p.sR = 120 + 40 * u;
      p.hL = p.hR = 8 * u;
      break;
  }
  return p;
}

class CoachPainter extends CustomPainter {
  CoachPainter(this.move, this.t);
  final Move move;
  final double t;

  @override
  void paint(Canvas c, Size size) {
    final k = size.height / 250;
    final ground = size.height - 20 * k;
    final cx = size.width / 2;
    final p = poseFor(move, t);
    double rad(double d) => d * math.pi / 180;
    Offset dir(double a) => Offset(math.sin(rad(a)), math.cos(rad(a)));
    const thigh = 46.0, shin = 46.0, torso = 62.0, upper = 34.0, fore = 32.0;

    double ext(double h, double kn) =>
        (thigh * math.cos(rad(h)) + shin * math.cos(rad(h - kn))) * k;
    final lift = math.max(ext(p.hL, p.kL), ext(p.hR, p.kR));
    final pelvis = Offset(cx, ground - lift - p.dy * k);
    final up = Offset(math.sin(rad(p.lean)), -math.cos(rad(p.lean)));
    final neck = pelvis + up * (torso * k);
    final head = neck + up * (20 * k);

    // Brillo de fondo
    c.drawCircle(
      Offset(cx, size.height * .5),
      size.height * .42,
      Paint()
        ..color = kMint.withAlpha(22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40),
    );
    // Suelo
    c.drawLine(
      Offset(cx - size.width * .35, ground),
      Offset(cx + size.width * .35, ground),
      Paint()
        ..color = const Color(0x22FFFFFF)
        ..strokeWidth = 3 * k
        ..strokeCap = StrokeCap.round,
    );

    Paint limb(bool front) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9 * k
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = front ? kMint : kMint.withAlpha(110);

    void leg(double h, double kn, bool front) {
      final knee = pelvis + dir(h) * (thigh * k);
      final foot = knee + dir(h - kn) * (shin * k);
      c.drawPath(
        Path()
          ..moveTo(pelvis.dx, pelvis.dy)
          ..lineTo(knee.dx, knee.dy)
          ..lineTo(foot.dx, foot.dy),
        limb(front),
      );
    }

    void arm(double s, double e, bool front) {
      final elbow = neck + dir(s) * (upper * k);
      final hand = elbow + dir(s + e) * (fore * k);
      c.drawPath(
        Path()
          ..moveTo(neck.dx, neck.dy)
          ..lineTo(elbow.dx, elbow.dy)
          ..lineTo(hand.dx, hand.dy),
        limb(front),
      );
    }

    leg(p.hR, p.kR, false);
    arm(p.sR, p.eR, false);
    c.drawLine(
      pelvis,
      neck,
      Paint()
        ..color = kInk
        ..strokeWidth = 11 * k
        ..strokeCap = StrokeCap.round,
    );
    leg(p.hL, p.kL, true);
    arm(p.sL, p.eL, true);
    c.drawCircle(head, 15 * k, Paint()..color = kInk);
    c.drawCircle(head + const Offset(6, -2) * k, 3 * k, Paint()..color = kBg);
  }

  @override
  bool shouldRepaint(covariant CoachPainter o) => o.t != t || o.move != move;
}

/// Coach animado: ejecuta el movimiento del paso activo y se detiene en los descansos.
class CoachView extends StatelessWidget {
  const CoachView({super.key, required this.move, required this.anim, required this.active, this.height = 240});
  final Move move;
  final Animation<double> anim;
  final bool active;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: double.infinity,
        child: AnimatedBuilder(
          animation: anim,
          builder: (_, __) => CustomPaint(
            painter: CoachPainter(active ? move : Move.idle, anim.value),
          ),
        ),
      );
}
