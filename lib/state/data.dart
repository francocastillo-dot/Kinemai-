import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/db.dart';
import '../core/exercises.dart';
import '../core/logic.dart';
import '../core/models.dart';
import '../core/pose.dart';

class AppData {
  const AppData({
    this.profile,
    this.lang,
    this.energyToday,
    this.sessions = const [],
    this.jumps = const [],
    this.loads = const [],
  });
  final Profile? profile;
  final String? lang;
  final int? energyToday;
  final List<SessionRow> sessions;
  final List<JumpRow> jumps;
  final List<LoadRow> loads;

  int get sessions3 {
    final lim =
        DateTime.now().subtract(const Duration(days: 3)).millisecondsSinceEpoch;
    return sessions.where((s) => s.ts >= lim).length;
  }

  int get rpeLast => sessions.isEmpty ? 0 : sessions.last.rpe;

  Feel? get feelLast {
    if (sessions.isEmpty) return null;
    final f = sessions.last.feel;
    return f == null ? null : Feel.values[f];
  }

  int? get readinessNow => energyToday == null
      ? null
      : readiness(
          energy: energyToday!, sessions3: sessions3, rpeLast: rpeLast);

  Band? get bandNow => readinessNow == null || profile == null
      ? null
      : bandFor(readinessNow!, profile!.goals);

  int get doneCount => sessions.length;

  DayKind get plannedToday {
    if (profile == null) return DayKind.rest;
    return weekPlan(profile!.perWeek)[DateTime.now().weekday - 1];
  }

  double kgFor(Ex ex) => nextKg(ex, profile?.level ?? Level.beginner, loads);
}

class SessionResult {
  const SessionResult({
    required this.kind,
    required this.readiness,
    required this.band,
    required this.rpe,
    required this.feel,
    required this.steps,
    required this.loads,
    required this.sets,
  });
  final DayKind kind;
  final int readiness;
  final Band band;
  final int rpe;
  final Feel feel;
  final int steps;
  final List<LoadRow> loads;
  final List<SetMetrics> sets;
}

final dataProvider =
    AsyncNotifierProvider<DataNotifier, AppData>(DataNotifier.new);

final localeProvider = Provider<Locale?>((ref) {
  final lang = ref.watch(dataProvider).valueOrNull?.lang;
  return lang == null ? null : Locale(lang);
});

class DataNotifier extends AsyncNotifier<AppData> {
  late Db _db;

  @override
  Future<AppData> build() async {
    _db = await Db.open();
    return _load();
  }

  Future<AppData> _load() async {
    final name = await _db.kv('name');
    Profile? profile;
    if (name != null) {
      int idx(String k, int max) {
        final v = int.tryParse('${_cache[k] ?? ''}') ?? 0;
        return v.clamp(0, max).toInt();
      }

      _cache['pos'] = await _db.kv('pos');
      _cache['level'] = await _db.kv('level');
      _cache['goal'] = await _db.kv('goal'); // formato anterior (un solo objetivo)
      _cache['goals'] = await _db.kv('goals');
      _cache['perWeek'] = await _db.kv('perWeek');
      profile = Profile(
        name: name,
        pos: Position.values[idx('pos', Position.values.length - 1)],
        level: Level.values[idx('level', Level.values.length - 1)],
        goals: _parseGoals(_cache['goals'], _cache['goal']),
        perWeek: int.tryParse('${_cache['perWeek'] ?? 3}')?.clamp(1, 7).toInt() ?? 3,
      );
    }
    return AppData(
      profile: profile,
      lang: await _db.kv('lang'),
      energyToday: await _db.energy(dayKey(DateTime.now())),
      sessions: await _db.sessions(),
      jumps: await _db.jumps(),
      loads: await _db.loads(),
    );
  }

  final Map<String, String?> _cache = {};

  Future<void> _refresh() async {
    state = AsyncData(await _load());
  }

  Future<void> saveProfile(Profile p) async {
    await _db.setKv('name', p.name);
    await _db.setKv('pos', '${p.pos.index}');
    await _db.setKv('level', '${p.level.index}');
    await _db.setKv('goals', p.goals.map((g) => g.index).join(','));
    await _db.setKv('perWeek', '${p.perWeek}');
    await _refresh();
  }

  Future<void> setLang(String? lang) async {
    if (lang == null) {
      await _db.delKv('lang');
    } else {
      await _db.setKv('lang', lang);
    }
    await _refresh();
  }

  Future<void> setEnergy(int e) async {
    await _db.setEnergy(dayKey(DateTime.now()), e);
    await _refresh();
  }

  Future<void> addJump(JumpRow j) async {
    await _db.addJump(j);
    await _refresh();
  }

  Future<void> finishSession(SessionResult r) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.addSession(SessionRow(
      ts: now,
      kind: r.kind.index,
      readiness: r.readiness,
      band: r.band.index,
      rpe: r.rpe,
      feel: r.feel.index,
      steps: r.steps,
    ));
    for (final l in r.loads) {
      await _db.addLoad(l);
    }
    for (var i = 0; i < r.sets.length; i++) {
      final m = r.sets[i];
      if (m.jumps.isEmpty) continue;
      final first = r.sets.first.best;
      final drop = (i > 0 && first > 0) ? (first - m.best) / first * 100 : 0.0;
      await _db.addJump(JumpRow(
        ts: now + i,
        cm: m.best,
        contact: m.contactS,
        rsi: (m.contactS != null && m.contactS! > 0)
            ? (m.best / 100) / m.contactS!
            : null,
        source: 'session',
        valgus: m.valgusDeg,
        symmetry: m.symmetryPct,
        drop: drop,
      ));
    }
    await _refresh();
  }
}

/// Lee los objetivos guardados ("0,2"); si solo existe el formato anterior
/// (un unico indice) lo usa, y si no hay nada devuelve Salto.
List<Goal> _parseGoals(String? raw, String? legacy) {
  final src = (raw != null && raw.trim().isNotEmpty) ? raw : legacy;
  final out = <Goal>{};
  for (final part in (src ?? '').split(',')) {
    final i = int.tryParse(part.trim());
    if (i != null && i >= 0 && i < Goal.values.length) out.add(Goal.values[i]);
  }
  if (out.isEmpty) return [Goal.jump];
  return Goal.values.where(out.contains).take(2).toList(); // maximo dos
}
