import 'dart:math' as math;
import 'dart:ui' show Size;

import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// Resultado de una serie analizada con la camara.
class SetMetrics {
  const SetMetrics(
      {required this.jumps, this.contactS, this.valgusDeg, this.symmetryPct});
  final List<double> jumps;
  final double? contactS;
  final double? valgusDeg;
  final double? symmetryPct;
  double get best => jumps.isEmpty ? 0 : jumps.reduce(math.max);
}

class _F {
  _F(this.t, this.ankleY, this.shoulderY, this.valgus, this.flexL, this.flexR);
  final int t;
  final double ankleY;
  final double shoulderY;
  final double? valgus;
  final double? flexL;
  final double? flexR;
}

double? _valgus(PoseLandmark hip, PoseLandmark knee, PoseLandmark ankle,
    double midX) {
  final dy = ankle.y - hip.y;
  if (dy.abs() < 1) return null;
  final lineX = hip.x + (ankle.x - hip.x) * (knee.y - hip.y) / dy;
  final sign = (midX - hip.x) >= 0 ? 1.0 : -1.0;
  final inward = (knee.x - lineX) * sign;
  final h = (knee.y - hip.y).abs();
  if (h < 1) return null;
  return math.atan2(inward, h) * 180 / math.pi;
}

double? _flex(PoseLandmark hip, PoseLandmark knee, PoseLandmark ankle) {
  final ax = hip.x - knee.x, ay = hip.y - knee.y;
  final bx = ankle.x - knee.x, by = ankle.y - knee.y;
  final la = math.sqrt(ax * ax + ay * ay), lb = math.sqrt(bx * bx + by * by);
  if (la < 1 || lb < 1) return null;
  final c = ((ax * bx + ay * by) / (la * lb)).clamp(-1.0, 1.0).toDouble();
  return 180 - math.acos(c) * 180 / math.pi;
}

/// Convierte la pose cuadro a cuadro en saltos (tiempo de vuelo), valgo,
/// simetria y tiempo de contacto. Todo en el dispositivo.
class PoseAnalyzer {
  final List<_F> _f = [];

  void reset() => _f.clear();

  void feed(Pose pose, int tMicros) {
    final lm = pose.landmarks;
    PoseLandmark? g(PoseLandmarkType t) {
      final p = lm[t];
      return (p != null && p.likelihood >= 0.5) ? p : null;
    }

    final lh = g(PoseLandmarkType.leftHip), rh = g(PoseLandmarkType.rightHip);
    final lk = g(PoseLandmarkType.leftKnee), rk = g(PoseLandmarkType.rightKnee);
    final la = g(PoseLandmarkType.leftAnkle),
        ra = g(PoseLandmarkType.rightAnkle);
    final ls = g(PoseLandmarkType.leftShoulder),
        rs = g(PoseLandmarkType.rightShoulder);
    if (la == null || ra == null || ls == null || rs == null) return;
    double? valgus, fl, fr;
    if (lh != null && rh != null && lk != null && rk != null) {
      final mid = (lh.x + rh.x) / 2;
      final v1 = _valgus(lh, lk, la, mid), v2 = _valgus(rh, rk, ra, mid);
      if (v1 != null && v2 != null) valgus = math.max(v1, v2);
      fl = _flex(lh, lk, la);
      fr = _flex(rh, rk, ra);
    }
    _f.add(_F(tMicros, (la.y + ra.y) / 2, (ls.y + rs.y) / 2, valgus, fl, fr));
  }

  SetMetrics analyze() {
    const empty = SetMetrics(jumps: []);
    final n = _f.length;
    if (n < 8) return empty;
    final y = List<double>.generate(n, (i) {
      final a = _f[math.max(0, i - 1)].ankleY;
      final b = _f[i].ankleY;
      final c = _f[math.min(n - 1, i + 1)].ankleY;
      final l = [a, b, c]..sort();
      return l[1];
    });
    final sorted = [...y]..sort();
    final ground = sorted[math.min(n - 1, (n * 0.9).floor())];
    final bh = _f.map((e) => e.ankleY - e.shoulderY).toList()..sort();
    final body = bh[bh.length ~/ 2];
    if (body <= 0) return empty;
    final thr = 0.03 * body;

    final jumps = <double>[];
    final starts = <int>[];
    final ends = <int>[];
    final lands = <int>[];
    int? s;
    for (var i = 0; i < n; i++) {
      final air = y[i] < ground - thr;
      if (air && s == null) s = i;
      if (!air && s != null) {
        final dt = (_f[i].t - _f[s].t) / 1e6;
        if (dt >= 0.2 && dt <= 1.0) {
          jumps.add(100 * 9.81 * dt * dt / 8);
          starts.add(_f[s].t);
          ends.add(_f[i].t);
          lands.add(i);
        }
        s = null;
      }
    }
    if (jumps.isEmpty) return empty;

    final gaps = <double>[];
    for (var k = 1; k < starts.length; k++) {
      final gap = (starts[k] - ends[k - 1]) / 1e6;
      if (gap >= 0.05 && gap <= 1.0) gaps.add(gap);
    }
    final contact =
        gaps.isEmpty ? null : gaps.reduce((a, b) => a + b) / gaps.length;

    double? valgusMax;
    final syms = <double>[];
    for (final li in lands) {
      double? mfl, mfr;
      for (var j = li; j < n && _f[j].t - _f[li].t <= 250000; j++) {
        final v = _f[j].valgus;
        if (v != null && (valgusMax == null || v > valgusMax)) valgusMax = v;
        final a = _f[j].flexL, b = _f[j].flexR;
        if (a != null && (mfl == null || a > mfl)) mfl = a;
        if (b != null && (mfr == null || b > mfr)) mfr = b;
      }
      if (mfl != null && mfr != null) {
        final hi = math.max(mfl, mfr), lo = math.min(mfl, mfr);
        syms.add(hi > 10 ? 100 * lo / hi : 100);
      }
    }
    return SetMetrics(
      jumps: jumps,
      contactS: contact,
      valgusDeg: valgusMax,
      symmetryPct:
          syms.isEmpty ? null : syms.reduce((a, b) => a + b) / syms.length,
    );
  }
}

/// Camara + ML Kit Pose Detection (modelo empaquetado, sin red).
class PoseCam {
  CameraController? ctrl;
  final PoseDetector _det = PoseDetector(
    options: PoseDetectorOptions(
      mode: PoseDetectionMode.stream,
      model: PoseDetectionModel.base,
    ),
  );
  final PoseAnalyzer analyzer = PoseAnalyzer();
  late CameraDescription _cam;
  bool _busy = false;
  bool recording = false;

  Future<void> init() async {
    final cams = await availableCameras();
    _cam = cams.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cams.first,
    );
    final c = CameraController(
      _cam,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.nv21,
    );
    await c.initialize();
    ctrl = c;
    await c.startImageStream(_onFrame);
  }

  InputImage? _toInput(CameraImage img) {
    final rot = InputImageRotationValue.fromRawValue(_cam.sensorOrientation);
    final fmt = InputImageFormatValue.fromRawValue(img.format.raw);
    if (rot == null || fmt != InputImageFormat.nv21 || img.planes.length != 1) {
      return null;
    }
    final pl = img.planes.first;
    return InputImage.fromBytes(
      bytes: pl.bytes,
      metadata: InputImageMetadata(
        size: Size(img.width.toDouble(), img.height.toDouble()),
        rotation: rot,
        format: InputImageFormat.nv21, // ya verificado arriba
        bytesPerRow: pl.bytesPerRow,
      ),
    );
  }

  Future<void> _onFrame(CameraImage img) async {
    if (!recording || _busy) return;
    _busy = true;
    final t = DateTime.now().microsecondsSinceEpoch;
    try {
      final input = _toInput(img);
      if (input != null) {
        final poses = await _det.processImage(input);
        if (poses.isNotEmpty) analyzer.feed(poses.first, t);
      }
    } catch (_) {
      // un cuadro perdido no detiene el analisis
    } finally {
      _busy = false;
    }
  }

  void startSet() {
    analyzer.reset();
    recording = true;
  }

  SetMetrics endSet() {
    recording = false;
    return analyzer.analyze();
  }

  Future<void> dispose() async {
    recording = false;
    try {
      await ctrl?.stopImageStream();
    } catch (_) {}
    await ctrl?.dispose();
    await _det.close();
  }
}
