enum Position { pg, sg, sf, pf, c }

enum Level { beginner, intermediate, advanced, competitive }

enum Goal { jump, reactivity, prevention, strength }

enum Band { recovery, base, power, elasticity }

enum Feel { easy, fair, hard }

enum DayKind { explosive, upper, rest }

class Profile {
  const Profile({
    required this.name,
    required this.pos,
    required this.level,
    required this.goals,
    required this.perWeek,
  });
  final String name;
  final Position pos;
  final Level level;
  /// Uno o varios objetivos de trabajo (siempre al menos uno).
  final List<Goal> goals;
  final int perWeek;
}

double _d(Object? v) => (v as num).toDouble();
double? _dn(Object? v) => v == null ? null : (v as num).toDouble();

class SessionRow {
  const SessionRow({
    required this.ts,
    required this.kind,
    required this.readiness,
    required this.band,
    required this.rpe,
    this.feel,
    required this.steps,
  });
  final int ts;
  final int kind;
  final int readiness;
  final int band;
  final int rpe;
  final int? feel;
  final int steps;

  Map<String, Object?> toMap() => {
        'ts': ts,
        'kind': kind,
        'readiness': readiness,
        'band': band,
        'rpe': rpe,
        'feel': feel,
        'steps': steps,
      };

  factory SessionRow.fromMap(Map<String, Object?> m) => SessionRow(
        ts: m['ts'] as int,
        kind: m['kind'] as int,
        readiness: m['readiness'] as int,
        band: m['band'] as int,
        rpe: m['rpe'] as int,
        feel: m['feel'] as int?,
        steps: m['steps'] as int,
      );
}

class JumpRow {
  const JumpRow({
    required this.ts,
    required this.cm,
    this.contact,
    this.rsi,
    required this.source,
    this.valgus,
    this.symmetry,
    this.drop,
  });
  final int ts;
  final double cm;
  final double? contact;
  final double? rsi;
  final String source;
  final double? valgus;
  final double? symmetry;
  final double? drop;

  Map<String, Object?> toMap() => {
        'ts': ts,
        'cm': cm,
        'contact': contact,
        'rsi': rsi,
        'source': source,
        'valgus': valgus,
        'symmetry': symmetry,
        'drop_pct': drop,
      };

  factory JumpRow.fromMap(Map<String, Object?> m) => JumpRow(
        ts: m['ts'] as int,
        cm: _d(m['cm']),
        contact: _dn(m['contact']),
        rsi: _dn(m['rsi']),
        source: m['source'] as String,
        valgus: _dn(m['valgus']),
        symmetry: _dn(m['symmetry']),
        drop: _dn(m['drop_pct']),
      );
}

class LoadRow {
  const LoadRow({
    required this.ts,
    required this.exercise,
    required this.kg,
    required this.reps,
    required this.sets,
    this.feel,
  });
  final int ts;
  final String exercise;
  final double kg;
  final int reps;
  final int sets;
  final int? feel;

  Map<String, Object?> toMap() => {
        'ts': ts,
        'exercise': exercise,
        'kg': kg,
        'reps': reps,
        'sets': sets,
        'feel': feel,
      };

  factory LoadRow.fromMap(Map<String, Object?> m) => LoadRow(
        ts: m['ts'] as int,
        exercise: m['exercise'] as String,
        kg: _d(m['kg']),
        reps: m['reps'] as int,
        sets: m['sets'] as int,
        feel: m['feel'] as int?,
      );
}
