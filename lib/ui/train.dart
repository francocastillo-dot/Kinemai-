import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models.dart';
import '../core/names.dart';
import '../core/pose.dart';
import '../state/data.dart';
import 'cam_widgets.dart';
import 'home.dart';
import 'theme.dart';
import 'widgets.dart';

double? _num(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

class TrainTab extends StatelessWidget {
  const TrainTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(l.trainTitle, style: tDisplay),
          const SizedBox(height: 24),
          const StartCard(),
          const SizedBox(height: 16),
          const JumpCard(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class JumpCard extends ConsumerStatefulWidget {
  const JumpCard({super.key});

  @override
  ConsumerState<JumpCard> createState() => _JumpCardState();
}

class _JumpCardState extends ConsumerState<JumpCard> {
  final cm = TextEditingController();
  final contact = TextEditingController();
  SetMetrics? cam;

  @override
  void dispose() {
    cm.dispose();
    contact.dispose();
    super.dispose();
  }

  double? get rsi {
    final j = _num(cm.text), c = _num(contact.text);
    if (j == null || c == null || j <= 0 || c <= 0) return null;
    return (j / 100) / c;
  }

  Future<void> _camera() async {
    final m = await Navigator.of(context).push<SetMetrics>(
      MaterialPageRoute(builder: (_) => const CamJumpScreen()),
    );
    if (m == null || !mounted) return;
    setState(() {
      cam = m;
      cm.text = m.best.toStringAsFixed(1);
      if (m.contactS != null) contact.text = m.contactS!.toStringAsFixed(2);
    });
  }

  Future<void> _save() async {
    final l = L.of(context);
    final j = _num(cm.text);
    if (j == null || j <= 0) {
      toast(context, l.jumpInvalid);
      return;
    }
    final c = _num(contact.text);
    final fromCam = cam != null;
    await ref.read(dataProvider.notifier).addJump(JumpRow(
          ts: DateTime.now().millisecondsSinceEpoch,
          cm: j,
          contact: (c != null && c > 0) ? c : null,
          rsi: rsi,
          source: fromCam ? 'camera' : 'manual',
          valgus: cam?.valgusDeg,
          symmetry: cam?.symmetryPct,
        ));
    if (!mounted) return;
    setState(() {
      cam = null;
      cm.clear();
      contact.clear();
    });
    toast(context, l.jumpSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final r = rsi;
    const keyboard = TextInputType.numberWithOptions(decimal: true);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.jumpTitle, style: tTitle),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: cm,
                  keyboardType: keyboard,
                  style: tBody.copyWith(color: kInk),
                  onChanged: (_) => setState(() {}),
                  decoration: deco(l.jumpCm),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: contact,
                  keyboardType: keyboard,
                  style: tBody.copyWith(color: kInk),
                  onChanged: (_) => setState(() {}),
                  decoration: deco(l.contactS),
                ),
              ),
            ],
          ),
          if (r != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Text(l.rsiLabel, style: tCaption),
                const SizedBox(width: 8),
                Text(r.toStringAsFixed(2), style: tDisplay.copyWith(color: kMint)),
              ],
            ),
          ],
          if (cam != null && cam!.jumps.isNotEmpty) ...[
            const SizedBox(height: 16),
            MetricsRows(cam!),
          ],
          const SizedBox(height: 24),
          BigButton(label: l.saveJump, onPressed: _save),
          const SizedBox(height: 16),
          BigButton(
            label: l.camMode,
            icon: Icons.videocam_rounded,
            outlined: true,
            onPressed: _camera,
          ),
        ],
      ),
    );
  }
}

class CamJumpScreen extends StatefulWidget {
  const CamJumpScreen({super.key});

  @override
  State<CamJumpScreen> createState() => _CamJumpScreenState();
}

class _CamJumpScreenState extends State<CamJumpScreen> {
  final PoseCam cam = PoseCam();
  bool ready = false;
  bool running = false;
  bool failed = false;
  SetMetrics? result;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      await cam.init();
      if (mounted) setState(() => ready = true);
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  void dispose() {
    cam.dispose();
    super.dispose();
  }

  void _toggle() {
    if (!running) {
      cam.startSet();
      setState(() {
        running = true;
        result = null;
      });
    } else {
      final m = cam.endSet();
      setState(() {
        running = false;
        result = m;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final c = cam.ctrl;
    final m = result;
    return Scaffold(
      appBar: AppBar(title: Text(l.camTitle, style: tTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(failed ? l.camError : l.camHint, style: tBody),
              const SizedBox(height: 16),
              Expanded(
                child: Center(
                  child: (ready && c != null)
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: AspectRatio(
                            aspectRatio: 1 / c.value.aspectRatio,
                            child: CameraPreview(c),
                          ),
                        )
                      : failed
                          ? const Icon(Icons.videocam_off_rounded, size: 48, color: kMint)
                          : const CircularProgressIndicator(color: kMint),
                ),
              ),
              const SizedBox(height: 16),
              if (m != null)
                m.jumps.isEmpty
                    ? Text(l.camNoJump, style: tBody)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${l.jumpsFound}: ${m.jumps.length}', style: tCaption),
                          const SizedBox(height: 8),
                          MetricsRows(m),
                          const SizedBox(height: 16),
                        ],
                      ),
              if (m != null && m.jumps.isNotEmpty) ...[
                BigButton(
                  label: l.camUse,
                  onPressed: () => Navigator.of(context).pop(m),
                ),
                const SizedBox(height: 8),
              ],
              BigButton(
                label: running ? l.camStop : l.camStart,
                icon: running ? Icons.stop_rounded : Icons.play_arrow_rounded,
                outlined: m != null && m.jumps.isNotEmpty,
                onPressed: ready ? _toggle : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
