import '../l10n/gen/app_localizations.dart';
import 'exercises.dart';
import 'models.dart';

typedef L = AppLocalizations;

String posName(L l, Position p) => switch (p) {
      Position.pg => l.posPg,
      Position.sg => l.posSg,
      Position.sf => l.posSf,
      Position.pf => l.posPf,
      Position.c => l.posC,
    };

String levelName(L l, Level v) => switch (v) {
      Level.beginner => l.lvlBeginner,
      Level.intermediate => l.lvlIntermediate,
      Level.advanced => l.lvlAdvanced,
      Level.competitive => l.lvlCompetitive,
    };

String goalName(L l, Goal g) => switch (g) {
      Goal.jump => l.goalJump,
      Goal.reactivity => l.goalReactivity,
      Goal.prevention => l.goalPrevention,
      Goal.strength => l.goalStrength,
    };

String bandName(L l, Band b) => switch (b) {
      Band.recovery => l.bandRecovery,
      Band.base => l.bandBase,
      Band.power => l.bandPower,
      Band.elasticity => l.bandElasticity,
    };

String kindName(L l, DayKind k) => switch (k) {
      DayKind.explosive => l.kindExplosive,
      DayKind.upper => l.kindUpper,
      DayKind.rest => l.kindRest,
    };

String feelName(L l, Feel f) => switch (f) {
      Feel.easy => l.feelEasy,
      Feel.fair => l.feelFair,
      Feel.hard => l.feelHard,
    };

String blockName(L l, Block b) => switch (b) {
      Block.warm => l.blockWarm,
      Block.act => l.blockAct,
      Block.exp => l.blockExp,
      Block.upper => l.blockUpper,
      Block.core => l.blockCore,
      Block.cool => l.blockCool,
    };

String intensityName(L l, String i) => switch (i) {
      'low' => l.intLow,
      'moderate' => l.intModerate,
      'high' => l.intHigh,
      _ => l.intMax,
    };

String weekdayName(L l, int i) => switch (i) {
      0 => l.wd0,
      1 => l.wd1,
      2 => l.wd2,
      3 => l.wd3,
      4 => l.wd4,
      5 => l.wd5,
      _ => l.wd6,
    };

String exName(L l, String id) => switch (id) {
      'easy_march' => l.exEasyMarch,
      'leg_swings' => l.exLegSwings,
      'glute_bridge' => l.exGluteBridge,
      'calf_raises' => l.exCalfRaises,
      'ankle_hops' => l.exAnkleHops,
      'pogo_jumps' => l.exPogoJumps,
      'box_jump' => l.exBoxJump,
      'depth_jump' => l.exDepthJump,
      'pushup' => l.exPushup,
      'db_bench' => l.exDbBench,
      'inverted_row' => l.exInvertedRow,
      'db_row' => l.exDbRow,
      'shoulder_press' => l.exShoulderPress,
      'lateral_raise' => l.exLateralRaise,
      'russian_twist' => l.exRussianTwist,
      'weighted_crunch' => l.exWeightedCrunch,
      'plank' => l.exPlank,
      'dead_bug' => l.exDeadBug,
      'hip_flexor_stretch' => l.exHipFlexorStretch,
      'box_breathing' => l.exBoxBreathing,
      _ => id,
    };

/// Nota del coach: 3 frases con reglas locales, sin ninguna API.
String coachNote(L l,
    {required int readiness, required Band band, required Feel? feel}) {
  final a = readiness < 45
      ? l.noteReadyLow
      : readiness < 65
          ? l.noteReadyMid
          : l.noteReadyHigh;
  final b = switch (band) {
    Band.recovery => l.noteBandRecovery,
    Band.base => l.noteBandBase,
    Band.power => l.noteBandPower,
    Band.elasticity => l.noteBandElasticity,
  };
  final c = switch (feel) {
    null => l.noteFeelNone,
    Feel.easy => l.noteFeelEasy,
    Feel.fair => l.noteFeelFair,
    Feel.hard => l.noteFeelHard,
  };
  return '$a $b $c';
}

String fmtKg(L l, double kg) => kg <= 0
    ? l.bodyweight
    : '${kg == kg.roundToDouble() ? kg.toInt() : kg.toStringAsFixed(1)} kg';
