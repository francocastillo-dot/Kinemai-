enum Move { idle, march, squat, hop, jump, push, pull, press, stretch }

enum Block { warm, act, exp, upper, core, cool }

class Ex {
  const Ex(this.id, this.block, this.move, {this.group = -1, this.baseKg = 0});
  final String id;
  final Block block;
  final Move move;

  /// Solo tren superior: 0 empuje, 1 traccion, 2 hombro, 3 core.
  final int group;
  final double baseKg;
}

const exercises = <Ex>[
  Ex('easy_march', Block.warm, Move.march),
  Ex('leg_swings', Block.warm, Move.stretch),
  Ex('glute_bridge', Block.act, Move.squat),
  Ex('calf_raises', Block.act, Move.hop),
  Ex('ankle_hops', Block.exp, Move.hop),
  Ex('pogo_jumps', Block.exp, Move.hop),
  Ex('box_jump', Block.exp, Move.jump),
  Ex('depth_jump', Block.exp, Move.jump),
  Ex('pushup', Block.upper, Move.push, group: 0),
  Ex('db_bench', Block.upper, Move.push, group: 0, baseKg: 10),
  Ex('inverted_row', Block.upper, Move.pull, group: 1),
  Ex('db_row', Block.upper, Move.pull, group: 1, baseKg: 10),
  Ex('shoulder_press', Block.upper, Move.press, group: 2, baseKg: 6),
  Ex('lateral_raise', Block.upper, Move.press, group: 2, baseKg: 4),
  Ex('russian_twist', Block.upper, Move.pull, group: 3, baseKg: 4),
  Ex('weighted_crunch', Block.upper, Move.squat, group: 3, baseKg: 5),
  Ex('plank', Block.core, Move.push),
  Ex('dead_bug', Block.core, Move.stretch),
  Ex('hip_flexor_stretch', Block.cool, Move.stretch),
  Ex('box_breathing', Block.cool, Move.idle),
];

Ex exById(String id) => exercises.firstWhere((e) => e.id == id);

Ex upperEx(int group, int variant) => exercises
    .where((e) => e.block == Block.upper && e.group == group)
    .toList()[variant % 2];
