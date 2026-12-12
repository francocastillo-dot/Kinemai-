import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/exercises.dart';
import '../core/logic.dart';
import '../core/models.dart';
import '../core/names.dart';
import '../state/data.dart';
import 'profile.dart';
import 'progress.dart';
import 'session.dart';
import 'theme.dart';
import 'train.dart';
import 'widgets.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final body = switch (index) {
      0 => const TodayTab(),
      1 => const WeekTab(),
      2 => const TrainTab(),
      3 => const ProgressTab(),
      _ => const ProfileTab(),
    };
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.today_rounded), label: l.tabToday),
          NavigationDestination(icon: const Icon(Icons.calendar_view_week_rounded), label: l.tabWeek),
          NavigationDestination(icon: const Icon(Icons.fitness_center_rounded), label: l.tabTrain),
          NavigationDestination(icon: const Icon(Icons.show_chart_rounded), label: l.tabProgress),
          NavigationDestination(icon: const Icon(Icons.person_rounded), label: l.tabProfile),
        ],
      ),
    );
  }
}

void openSession(BuildContext context, DayKind kind) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => SessionScreen(kind: kind)),
  );
}

class EnergyCard extends ConsumerWidget {
  const EnergyCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final cur = ref.watch(dataProvider).requireValue.energyToday;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.energyQ, style: tTitle),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var e = 1; e <= 5; e++) ...[
                if (e > 1) const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => ref.read(dataProvider.notifier).setEnergy(e),
                    child: Container(
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: cur == e ? kMint : kCard2,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '$e',
                        style: tTitle.copyWith(
                            color: cur == e ? const Color(0xFF05241A) : kInk),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l.energyLow, style: tCaption),
              Text(l.energyHigh, style: tCaption),
            ],
          ),
        ],
      ),
    );
  }
}

class StartCard extends ConsumerWidget {
  const StartCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final d = ref.watch(dataProvider).requireValue;
    final kind = d.plannedToday;
    final band = d.bandNow;
    if (kind == DayKind.rest) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.kindRest, style: tTitle),
            const SizedBox(height: 8),
            Text(l.restBody, style: tBody),
            const SizedBox(height: 24),
            BigButton(
              label: l.trainAnyway,
              outlined: true,
              onPressed: band == null
                  ? null
                  : () => openSession(context, DayKind.explosive),
            ),
            if (band == null) ...[
              const SizedBox(height: 8),
              Text(l.needCheckin, style: tCaption),
            ],
          ],
        ),
      );
    }
    final rx = rxFor(band ?? Band.base);
    final ids = routineIds(
      kind: kind,
      band: band ?? Band.base,
      profile: d.profile!,
      doneCount: d.doneCount,
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.todayPlanTitle, style: tCaption),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            Pill(kindName(l, kind), accent: true),
            if (band != null) Pill(bandName(l, band)),
          ]),
          const SizedBox(height: 16),
          Text(exName(l, rx.ex), style: tTitle),
          const SizedBox(height: 8),
          Text(l.volumeContacts(rx.sets, rx.contacts), style: tBody),
          const SizedBox(height: 8),
          Text(ids.map((i) => exName(l, i)).join(' · '), style: tCaption),
          const SizedBox(height: 24),
          BigButton(
            label: l.startSession,
            icon: Icons.play_arrow_rounded,
            onPressed: band == null ? null : () => openSession(context, kind),
          ),
          if (band == null) ...[
            const SizedBox(height: 8),
            Text(l.needCheckin, style: tCaption),
          ],
        ],
      ),
    );
  }
}

class TodayTab extends ConsumerWidget {
  const TodayTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final d = ref.watch(dataProvider).requireValue;
    final r = d.readinessNow;
    final band = d.bandNow;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(l.greeting(d.profile!.name), style: tDisplay),
          const SizedBox(height: 24),
          const EnergyCard(),
          if (r != null && band != null) ...[
            const SizedBox(height: 16),
            AppCard(
              child: Row(
                children: [
                  Ring(
                    value: (r - 20) / 78,
                    size: 144,
                    child: Text('$r', style: tDisplay.copyWith(color: kMint)),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.readinessTitle, style: tCaption),
                        const SizedBox(height: 8),
                        Text(bandName(l, band), style: tTitle),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              color: kCard2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.coachNoteTitle, style: tCaption),
                  const SizedBox(height: 8),
                  Text(
                    coachNote(l, readiness: r, band: band, feel: d.feelLast),
                    style: tBody.copyWith(color: kInk),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          const StartCard(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class WeekTab extends ConsumerWidget {
  const WeekTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final d = ref.watch(dataProvider).requireValue;
    final prof = d.profile!;
    final band = d.bandNow ?? Band.base;
    final plan = weekPlan(prof.perWeek);
    final today = DateTime.now().weekday - 1;
    final rx = rxFor(band);
    var order = 0;
    final cards = <Widget>[];
    for (var i = 0; i < 7; i++) {
      final kind = plan[i];
      final isToday = i == today;
      Widget body;
      if (kind == DayKind.rest) {
        body = Text(l.restBody, style: tCaption);
      } else {
        final ids = routineIds(
          kind: kind,
          band: band,
          profile: prof,
          doneCount: d.doneCount + order,
        );
        order++;
        final upper = ids.where((e) => exById(e).block == Block.upper).toList();
        final isExp = kind == DayKind.explosive;
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Labeled(
              l.exerciseLabel,
              Text(
                isExp
                    ? '${exName(l, rx.ex)} · ${intensityName(l, rx.intensity)}'
                    : upper.map((e) => exName(l, e)).join(' · '),
                style: tBodyBold,
              ),
            ),
            const SizedBox(height: 16),
            Labeled(
              l.volumeLabel,
              Text(
                isExp
                    ? l.volumeContacts(rx.sets, rx.contacts)
                    : '${upperSets(prof.level, band)} × ${upperReps(prof.goals)}',
                style: tBody,
              ),
            ),
            const SizedBox(height: 16),
            Labeled(
              l.routineLabel,
              Text(ids.map((e) => exName(l, e)).join(' · '), style: tCaption),
            ),
          ],
        );
      }
      cards.add(Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isToday ? kMint.withAlpha(140) : Colors.transparent),
        ),
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(weekdayName(l, i), style: tTitle)),
                  if (isToday) ...[Pill(l.todayBadge, accent: true), const SizedBox(width: 8)],
                  Pill(kindName(l, kind), accent: kind != DayKind.rest),
                ],
              ),
              const SizedBox(height: 16),
              body,
            ],
          ),
        ),
      ));
    }
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(l.weekTitle, style: tDisplay),
          const SizedBox(height: 24),
          ...cards,
        ],
      ),
    );
  }
}
