import 'exercises.dart';
import 'models.dart';

/// Readiness (20 a 98).
int readiness({
  required int energy,
  required int sessions3,
  required int rpeLast,
}) =>
    (46 + energy * 9 - sessions3 * 5 - (rpeLast * 1.6).round())
        .clamp(20, 98)
        .toInt();

/// Si entre los objetivos esta Prevencion, las bandas altas bajan un nivel.
Band bandFor(int r, List<Goal> goals) {
  final prevention = goals.contains(Goal.prevention);
  if (r < 45) return Band.recovery;
  if (r < 65) return Band.base;
  if (r < 82) return prevention ? Band.base : Band.power;
  return prevention ? Band.power : Band.elasticity;
}

class Rx {
  const Rx(this.ex, this.sets, this.contacts, this.rest, this.intensity);
  final String ex;
  final int sets;
  final int contacts;
  final int rest;

  /// low, moderate, high, max
  final String intensity;
}

Rx rxFor(Band b) {
  switch (b) {
    case Band.recovery:
      return const Rx('ankle_hops', 2, 8, 45, 'low');
    case Band.base:
      return const Rx('pogo_jumps', 3, 10, 60, 'moderate');
    case Band.power:
      return const Rx('box_jump', 4, 5, 90, 'high');
    case Band.elasticity:
      return const Rx('depth_jump', 4, 4, 120, 'max');
  }
}

const _patterns = <int, List<int>>{
  1: [0],
  2: [0, 3],
  3: [0, 2, 4],
  4: [0, 1, 3, 4],
  5: [0, 1, 2, 4, 5],
  6: [0, 1, 2, 3, 4, 5],
  7: [0, 1, 2, 3, 4, 5, 6],
};

/// 7 posiciones (lunes a domingo). El primer dia es explosivo, el segundo
/// tren superior y asi alternando.
List<DayKind> weekPlan(int perWeek) {
  final days = _patterns[perWeek.clamp(1, 7).toInt()]!;
  final out = List<DayKind>.filled(7, DayKind.rest);
  for (var i = 0; i < days.length; i++) {
    out[days[i]] = i.isEven ? DayKind.explosive : DayKind.upper;
  }
  return out;
}

double defaultKg(Ex ex, Level l) {
  if (ex.baseKg == 0) return 0;
  const mult = [0.5, 1.0, 1.4, 1.8];
  return ((ex.baseKg * mult[l.index]) / 2.5).round() * 2.5;
}

/// Carga de la proxima vez: sube 2,5 kg si la ultima fue "facil".
double nextKg(Ex ex, Level l, List<LoadRow> loads) {
  LoadRow? last;
  for (final r in loads) {
    if (r.exercise == ex.id) last = r;
  }
  if (last == null) return defaultKg(ex, l);
  return last.kg + (last.feel == Feel.easy.index ? 2.5 : 0);
}

enum StepKind { prep, work, rest }

class TrainStep {
  const TrainStep(
      this.ex, this.kind, this.seconds, this.setNo, this.sets, this.reps, this.kg);
  final Ex ex;
  final StepKind kind;
  final int seconds;
  final int setNo;
  final int sets;
  final int reps;
  final double kg;
}

int upperSets(Level l, Band b) {
  const base = [2, 3, 3, 4];
  final s = base[l.index];
  return b == Band.recovery ? (s - 1).clamp(1, 9).toInt() : s;
}

/// Fuerza sola: 6 reps. Prevencion sola: 12. Cualquier otra mezcla: 8.
int upperReps(List<Goal> goals) {
  final strength = goals.contains(Goal.strength);
  final prevention = goals.contains(Goal.prevention);
  if (strength && !prevention) return 6;
  if (prevention && !strength) return 12;
  return 8;
}

List<TrainStep> buildSession({
  required DayKind kind,
  required Band band,
  required Profile profile,
  required int doneCount,
  required double Function(Ex) kgFor,
}) {
  final steps = <TrainStep>[];

  void add(Ex ex,
      {required int sets,
      required int work,
      required int rest,
      int reps = 0,
      double kg = 0}) {
    steps.add(TrainStep(ex, StepKind.prep, 5, 1, sets, reps, kg));
    for (var s = 1; s <= sets; s++) {
      steps.add(TrainStep(ex, StepKind.work, work, s, sets, reps, kg));
      if (s < sets && rest > 0) {
        steps.add(TrainStep(ex, StepKind.rest, rest, s, sets, reps, kg));
      }
    }
  }

  // Calentamiento
  add(exById('easy_march'), sets: 1, work: 60, rest: 0);
  add(exById('leg_swings'), sets: 1, work: 40, rest: 0);
  // Activacion
  add(exById('glute_bridge'), sets: 2, work: 30, rest: 15);
  add(exById('calf_raises'), sets: 2, work: 25, rest: 15);
  // Bloque explosivo
  final rx = rxFor(band);
  final expSets =
      kind == DayKind.upper ? ((rx.sets + 1) ~/ 2).clamp(2, 9).toInt() : rx.sets;
  add(exById(rx.ex),
      sets: expSets,
      work: (rx.contacts * 2).clamp(15, 99).toInt(),
      rest: rx.rest,
      reps: rx.contacts);
  // Bloque de tren superior (empuje, traccion, hombro, core)
  final count = kind == DayKind.upper ? 2 : 1;
  final g = doneCount % 4;
  final variant = (doneCount ~/ 4) % 2;
  final reps = upperReps(profile.goals);
  final sets = upperSets(profile.level, band);
  for (var i = 0; i < count; i++) {
    final ex = upperEx((g + i) % 4, variant);
    add(ex,
        sets: sets,
        work: (reps * 3).clamp(20, 99).toInt(),
        rest: band == Band.recovery ? 45 : 60,
        reps: reps,
        kg: kgFor(ex));
  }
  // Core
  add(exById('plank'), sets: 2, work: 30, rest: 20);
  add(exById('dead_bug'), sets: 2, work: 30, rest: 20);
  // Vuelta a la calma
  add(exById('hip_flexor_stretch'), sets: 1, work: 40, rest: 0);
  add(exById('box_breathing'), sets: 1, work: 45, rest: 0);
  return steps;
}

List<String> routineIds({
  required DayKind kind,
  required Band band,
  required Profile profile,
  required int doneCount,
}) =>
    buildSession(
      kind: kind,
      band: band,
      profile: profile,
      doneCount: doneCount,
      kgFor: (_) => 0,
    ).map((s) => s.ex.id).toSet().toList();
