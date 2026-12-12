import 'package:flutter_test/flutter_test.dart';
import 'package:kinemai/core/exercises.dart';
import 'package:kinemai/core/logic.dart';
import 'package:kinemai/core/models.dart';

const _p = Profile(
  name: 'Test',
  pos: Position.pg,
  level: Level.intermediate,
  goals: [Goal.jump],
  perWeek: 3,
);

void main() {
  test('readiness sigue la formula y se acota a 20..98', () {
    expect(readiness(energy: 5, sessions3: 0, rpeLast: 0), 91);
    expect(readiness(energy: 1, sessions3: 3, rpeLast: 10), 24);
    expect(readiness(energy: 1, sessions3: 6, rpeLast: 10), 20);
  });

  test('bandas del dia y regla de prevencion', () {
    expect(bandFor(44, [Goal.jump]), Band.recovery);
    expect(bandFor(45, [Goal.jump]), Band.base);
    expect(bandFor(64, [Goal.jump]), Band.base);
    expect(bandFor(65, [Goal.jump]), Band.power);
    expect(bandFor(81, [Goal.jump]), Band.power);
    expect(bandFor(82, [Goal.jump]), Band.elasticity);
    expect(bandFor(70, [Goal.prevention]), Band.base);
    expect(bandFor(90, [Goal.prevention]), Band.power);
  });

  test('varios objetivos: prevencion manda en las bandas y mezcla reps', () {
    expect(bandFor(90, [Goal.jump, Goal.prevention]), Band.power);
    expect(bandFor(90, [Goal.jump, Goal.reactivity]), Band.elasticity);
    expect(upperReps([Goal.strength]), 6);
    expect(upperReps([Goal.prevention]), 12);
    expect(upperReps([Goal.strength, Goal.prevention]), 8);
    expect(upperReps([Goal.jump, Goal.strength]), 6);
  });

  test('plan semanal alterna explosivo y tren superior', () {
    expect(weekPlan(3), [
      DayKind.explosive,
      DayKind.rest,
      DayKind.upper,
      DayKind.rest,
      DayKind.explosive,
      DayKind.rest,
      DayKind.rest,
    ]);
    expect(weekPlan(7).where((d) => d != DayKind.rest).length, 7);
    expect(weekPlan(1).where((d) => d != DayKind.rest).length, 1);
  });

  test('progresion: facil sube 2,5 kg, justa mantiene', () {
    final ex = exById('db_bench');
    expect(nextKg(ex, Level.intermediate, []), 10);
    final easy = [
      LoadRow(
          ts: 1,
          exercise: 'db_bench',
          kg: 10,
          reps: 8,
          sets: 3,
          feel: Feel.easy.index)
    ];
    final fair = [
      LoadRow(
          ts: 1,
          exercise: 'db_bench',
          kg: 10,
          reps: 8,
          sets: 3,
          feel: Feel.fair.index)
    ];
    expect(nextKg(ex, Level.intermediate, easy), 12.5);
    expect(nextKg(ex, Level.intermediate, fair), 10);
  });

  test('la sesion trae todos los bloques y empieza con preparacion', () {
    final s = buildSession(
      kind: DayKind.explosive,
      band: Band.power,
      profile: _p,
      doneCount: 0,
      kgFor: (e) => defaultKg(e, _p.level),
    );
    expect(s.first.kind, StepKind.prep);
    final blocks = s.map((e) => e.ex.block).toSet();
    expect(blocks.length, Block.values.length);
    expect(s.last.kind, StepKind.work);
  });
}
