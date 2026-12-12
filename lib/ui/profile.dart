import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models.dart';
import '../core/names.dart';
import '../state/data.dart';
import 'theme.dart';
import 'widgets.dart';

class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final lang = ref.watch(dataProvider).valueOrNull?.lang ?? 'auto';
    return Labeled(
      l.language,
      SegmentedButton<String>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: 'auto', label: Text(l.langAuto)),
          ButtonSegment(value: 'es', label: Text(l.langEs)),
          ButtonSegment(value: 'en', label: Text(l.langEn)),
        ],
        selected: {lang},
        onSelectionChanged: (s) => ref
            .read(dataProvider.notifier)
            .setLang(s.first == 'auto' ? null : s.first),
      ),
    );
  }
}

class ProfileForm extends ConsumerStatefulWidget {
  const ProfileForm({super.key, required this.cta});
  final String cta;

  @override
  ConsumerState<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<ProfileForm> {
  late final TextEditingController name;
  late Position pos;
  late Level level;
  late Set<Goal> goals;
  late int perWeek;

  @override
  void initState() {
    super.initState();
    final p = ref.read(dataProvider).valueOrNull?.profile;
    name = TextEditingController(text: p?.name ?? '');
    pos = p?.pos ?? Position.pg;
    level = p?.level ?? Level.beginner;
    goals = {...(p?.goals ?? const [Goal.jump])};
    perWeek = p?.perWeek ?? 3;
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = L.of(context);
    final n = name.text.trim();
    if (n.isEmpty) {
      toast(context, l.nameRequired);
      return;
    }
    await ref.read(dataProvider.notifier).saveProfile(
        Profile(
            name: n,
            pos: pos,
            level: level,
            goals: Goal.values.where(goals.contains).toList(),
            perWeek: perWeek));
    if (mounted) toast(context, l.saved);
  }

  Widget _chips<T>(List<T> values, T current, String Function(T) label,
          void Function(T) pick) =>
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final v in values)
            ChoiceChip(
              label: Text(label(v)),
              selected: v == current,
              onSelected: (_) => setState(() => pick(v)),
            ),
        ],
      );

  // Seleccion de hasta dos objetivos: siempre queda al menos uno marcado.
  Widget _goalChips(L l) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final g in Goal.values)
            FilterChip(
              label: Text(goalName(l, g)),
              selected: goals.contains(g),
              onSelected: (on) {
                // Máximo dos objetivos (mínimo uno)
                if (on && goals.length >= 2) {
                  toast(context, l.goalsMax);
                  return;
                }
                setState(() {
                  if (on) {
                    goals.add(g);
                  } else if (goals.length > 1) {
                    goals.remove(g);
                  }
                });
              },
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: name,
          style: tBody.copyWith(color: kInk),
          textCapitalization: TextCapitalization.words,
          decoration: deco(l.fieldName),
        ),
        const SizedBox(height: 24),
        Labeled(l.fieldPosition,
            _chips<Position>(Position.values, pos, (v) => posName(l, v), (v) => pos = v)),
        const SizedBox(height: 24),
        Labeled(l.fieldLevel,
            _chips<Level>(Level.values, level, (v) => levelName(l, v), (v) => level = v)),
        const SizedBox(height: 24),
        Labeled(
          l.fieldGoal,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _goalChips(l),
              const SizedBox(height: 8),
              Text(l.goalsHint, style: tCaption),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Labeled(
          l.fieldSessions,
          _chips<int>([1, 2, 3, 4, 5, 6, 7], perWeek, (v) => '$v', (v) => perWeek = v),
        ),
        const SizedBox(height: 32),
        BigButton(label: widget.cta, onPressed: _save),
      ],
    );
  }
}

class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Text(l.setupTitle, style: tDisplay),
            const SizedBox(height: 16),
            Text(l.setupSubtitle, style: tBody),
            const SizedBox(height: 32),
            const LanguageSelector(),
            const SizedBox(height: 32),
            ProfileForm(cta: l.setupCta),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(l.profileTitle, style: tDisplay),
          const SizedBox(height: 24),
          ProfileForm(cta: l.saveChanges),
          const SizedBox(height: 32),
          const LanguageSelector(),
          const SizedBox(height: 24),
          Text(l.privacyNote, style: tCaption),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
