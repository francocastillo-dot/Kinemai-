import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/exercises.dart';
import '../core/logic.dart';
import '../core/models.dart';
import '../core/names.dart';
import '../core/pose.dart';
import '../state/data.dart';
import 'cam_widgets.dart';
import 'coach.dart';
import 'theme.dart';
import 'widgets.dart';

enum _Phase { run, summary, saved }

class SessionScreen extends ConsumerStatefulWidget {
  const SessionScreen({super.key, required this.kind});
  final DayKind kind;

  @override
  ConsumerState<SessionScreen> createState() => _SessionState();
}

class _SessionState extends ConsumerState<SessionScreen>
    with SingleTickerProviderStateMixin {
  late final List<TrainStep> steps;
  late final int ready;
  late final Band band;
  late final AnimationController anim;
  Timer? timer;
  int i = 0;
  late int left;
  bool paused = false;
  bool early = false;
  _Phase phase = _Phase.run;
  final Map<String, int> doneSets = {};
  final List<SetMetrics> sets = [];
  PoseCam? cam;
  bool camLoading = false;
  int rpe = 6;
  Feel feel = Feel.fair;

  @override
  void initState() {
    super.initState();
    final d = ref.read(dataProvider).requireValue;
    ready = d.readinessNow ?? 60;
    band = d.bandNow ?? Band.base;
    steps = buildSession(
      kind: widget.kind,
      band: band,
      profile: d.profile!,
      doneCount: d.doneCount,
      kgFor: d.kgFor,
    );
    left = steps.first.seconds;
    anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600))
      ..repeat();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    timer?.cancel();
    anim.dispose();
    cam?.dispose();
    super.dispose();
  }

  TrainStep get cur => steps[i];

  bool _isExpWork(TrainStep s) =>
      s.kind == StepKind.work && s.ex.block == Block.exp;

  void _tick() {
    if (!mounted || paused || phase != _Phase.run) return;
    if (left <= 1) {
      _advance(true);
    } else {
      setState(() => left--);
    }
  }

  void _closeSet() {
    final c = cam;
    if (c != null && c.recording) {
      final m = c.endSet();
      if (m.jumps.isNotEmpty) sets.add(m);
    }
  }

  void _advance(bool completed) {
    final s = cur;
    if (s.kind == StepKind.work) {
      if (completed) doneSets[s.ex.id] = (doneSets[s.ex.id] ?? 0) + 1;
      if (_isExpWork(s)) _closeSet();
    }
    if (i + 1 >= steps.length) {
      _toSummary(false);
      return;
    }
    setState(() {
      i++;
      left = steps[i].seconds;
    });
    if (_isExpWork(cur)) cam?.startSet();
  }

  void _toSummary(bool wasEarly) {
    if (_isExpWork(cur)) _closeSet();
    timer?.cancel();
    cam?.dispose();
    cam = null;
    setState(() {
      early = wasEarly;
      phase = _Phase.summary;
    });
  }

  Future<void> _toggleCam() async {
    final l = L.of(context);
    if (cam != null) {
      final old = cam!;
      setState(() => cam = null);
      await old.dispose();
      return;
    }
    if (camLoading) return;
    setState(() => camLoading = true);
    final c = PoseCam();
    try {
      await c.init();
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() => cam = c);
      if (_isExpWork(cur)) c.startSet();
    } catch (_) {
      await c.dispose();
      if (mounted) toast(context, l.camError);
    } finally {
      if (mounted) setState(() => camLoading = false);
    }
  }

  Future<void> _confirmEnd() async {
    final l = L.of(context);
    setState(() => paused = true);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCard,
        title: Text(l.finishEarlyQ, style: tTitle),
        content: Text(l.finishEarlyBody, style: tBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.keepGoing)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.endNow)),
        ],
      ),
    );
    if (!mounted) return;
    if (ok == true) {
      _toSummary(true);
    } else {
      setState(() => paused = false);
    }
  }

  Future<void> _save() async {
    final loads = <LoadRow>[];
    final now = DateTime.now().millisecondsSinceEpoch;
    final seen = <String>{};
    for (final s in steps) {
      if (s.ex.block != Block.upper || !seen.add(s.ex.id)) continue;
      final n = doneSets[s.ex.id] ?? 0;
      if (n > 0) {
        loads.add(LoadRow(
          ts: now,
          exercise: s.ex.id,
          kg: s.kg,
          reps: s.reps,
          sets: n,
          feel: feel.index,
        ));
      }
    }
    final stepsDone = early ? i : steps.length;
    await ref.read(dataProvider.notifier).finishSession(SessionResult(
          kind: widget.kind,
          readiness: ready,
          band: band,
          rpe: rpe,
          feel: feel,
          steps: stepsDone,
          loads: loads,
          sets: sets,
        ));
    if (mounted) setState(() => phase = _Phase.saved);
  }

  String _clock(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: phase == _Phase.saved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && phase == _Phase.run) _confirmEnd();
      },
      child: switch (phase) {
        _Phase.run => _run(context),
        _Phase.summary => _summary(context),
        _Phase.saved => _saved(context),
      },
    );
  }

  Widget _run(BuildContext context) {
    final l = L.of(context);
    final s = cur;
    final label = switch (s.kind) {
      StepKind.prep => l.stepPrep,
      StepKind.work => l.stepWork,
      StepKind.rest => l.stepRest,
    };
    final isUpperWork = s.ex.block == Block.upper && s.kind == StepKind.work;
    return Scaffold(
      appBar: AppBar(
        title: Text(blockName(l, s.ex.block), style: tTitle),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: _confirmEnd,
        ),
        actions: [
          IconButton(
            tooltip: l.camToggle,
            icon: camLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: kMint))
                : Icon(cam != null ? Icons.videocam_rounded : Icons.videocam_off_outlined,
                    color: cam != null ? kMint : null),
            onPressed: _toggleCam,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            children: [
              LinearProgressIndicator(
                value: i / steps.length,
                minHeight: 4,
                color: kMint,
                backgroundColor: kCard2,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Pill(label, accent: s.kind == StepKind.work),
                  const SizedBox(width: 8),
                  if (s.sets > 1 && s.kind != StepKind.prep)
                    Pill(l.setOf(s.setNo, s.sets)),
                  const Spacer(),
                  if (cam != null) MiniPreview(cam!),
                ],
              ),
              Expanded(
                child: CoachView(
                  move: s.ex.move,
                  anim: anim,
                  active: s.kind != StepKind.rest && !paused,
                ),
              ),
              Text(exName(l, s.ex.id), style: tTitle, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              if (isUpperWork || (s.ex.block == Block.upper && s.kind != StepKind.work))
                Text('${l.repsCount(s.reps)} · ${fmtKg(l, s.kg)}', style: tBody)
              else if (s.ex.block == Block.exp)
                Text(l.volumeContacts(s.sets, s.reps), style: tBody)
              else
                const SizedBox(height: 22),
              const SizedBox(height: 8),
              Text(
                _clock(left),
                style: tDisplay.copyWith(
                    fontSize: 72,
                    color: s.kind == StepKind.rest ? ink(153) : kMint),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 20,
                child: sets.isEmpty
                    ? null
                    : Text(
                        l.camSetResult(sets.length, sets.last.best.round().toString()),
                        style: tCaption),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: BigButton(
                      label: paused ? l.resume : l.pause,
                      icon: paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                      onPressed: () => setState(() => paused = !paused),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: BigButton(
                      label: l.skip,
                      icon: Icons.skip_next_rounded,
                      outlined: true,
                      onPressed: () => _advance(false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: _confirmEnd, child: Text(l.finishEarly)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summary(BuildContext context) {
    final l = L.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Text(early ? l.summaryEarly : l.summaryDone, style: tDisplay),
            const SizedBox(height: 32),
            Text(l.rpeQ, style: tTitle),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: rpe.toDouble(),
                    min: 1,
                    max: 10,
                    divisions: 9,
                    label: '$rpe',
                    onChanged: (v) => setState(() => rpe = v.round()),
                  ),
                ),
                SizedBox(
                  width: 40,
                  child: Text('$rpe',
                      style: tTitle.copyWith(color: kMint), textAlign: TextAlign.end),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(l.feelQ, style: tTitle),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in Feel.values)
                  ChoiceChip(
                    label: Text(feelName(l, f)),
                    selected: feel == f,
                    onSelected: (_) => setState(() => feel = f),
                  ),
              ],
            ),
            const SizedBox(height: 32),
            BigButton(label: l.saveSession, onPressed: _save),
          ],
        ),
      ),
    );
  }

  Widget _saved(BuildContext context) {
    final l = L.of(context);
    final total = doneSets.values.fold<int>(0, (a, b) => a + b);
    final best = sets.isEmpty ? 0.0 : sets.map((m) => m.best).reduce((a, b) => a > b ? a : b);
    final first = sets.isEmpty ? 0.0 : sets.first.best;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: kMint.withAlpha(36),
                  boxShadow: [BoxShadow(color: kMint.withAlpha(90), blurRadius: 32)],
                ),
                child: const Icon(Icons.check_rounded, size: 56, color: kMint),
              ),
            ),
            const SizedBox(height: 24),
            Text(early ? l.summaryEarly : l.summaryDone,
                style: tDisplay, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Pill('${l.statSets}: $total', accent: true),
                if (best > 0) Pill('${l.statBest}: ${best.round()} cm'),
                Pill('RPE $rpe'),
              ],
            ),
            const SizedBox(height: 24),
            AppCard(
              color: kCard2,
              child: Text(
                coachNote(l, readiness: ready, band: band, feel: feel),
                style: tBody.copyWith(color: kInk),
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.mechanicsTitle, style: tCaption),
                  const SizedBox(height: 16),
                  if (sets.isEmpty)
                    Text(l.noMechanics, style: tBody)
                  else
                    for (var k = 0; k < sets.length; k++) ...[
                      if (k > 0) const SizedBox(height: 16),
                      Text(l.camSetResult(k + 1, sets[k].best.round().toString()),
                          style: tBodyBold),
                      const SizedBox(height: 8),
                      MetricsRows(
                        sets[k],
                        drop: (k > 0 && first > 0)
                            ? (first - sets[k].best) / first * 100
                            : null,
                      ),
                    ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            BigButton(label: l.closeBtn, onPressed: () => Navigator.of(context).pop()),
          ],
        ),
      ),
    );
  }
}
