import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/names.dart';
import '../state/data.dart';
import 'cam_widgets.dart';
import 'theme.dart';
import 'widgets.dart';
import '../core/pose.dart';

class MiniChart extends StatelessWidget {
  const MiniChart({super.key, required this.title, required this.values, this.decimals = 0});
  final String title;
  final List<double> values;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    final spots = [
      for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i]),
    ];
    final lo = values.reduce(math.min), hi = values.reduce(math.max);
    final pad = (hi - lo) < 1 ? 1.0 : (hi - lo) * 0.15;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: tCaption)),
              Text(values.last.toStringAsFixed(decimals),
                  style: tTitle.copyWith(color: kMint)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: math.max(1, values.length - 1).toDouble(),
                minY: lo - pad,
                maxY: hi + pad,
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineTouchData: LineTouchData(enabled: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: values.length > 2,
                    color: kMint,
                    barWidth: 3,
                    dotData: FlDotData(show: values.length < 25),
                    belowBarData: BarAreaData(show: true, color: kMint.withAlpha(30)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProgressTab extends ConsumerStatefulWidget {
  const ProgressTab({super.key});

  @override
  ConsumerState<ProgressTab> createState() => _ProgressTabState();
}

class _ProgressTabState extends ConsumerState<ProgressTab> {
  String? selected;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final d = ref.watch(dataProvider).requireValue;
    final rsi = [for (final j in d.jumps) if (j.rsi != null) j.rsi!];
    final jumps = [for (final j in d.jumps) j.cm];
    final ready = [for (final s in d.sessions) s.readiness.toDouble()];
    final rpe = [for (final s in d.sessions) s.rpe.toDouble()];
    final exIds = <String>[];
    for (final r in d.loads) {
      if (!exIds.contains(r.exercise)) exIds.add(r.exercise);
    }
    final sel = (selected != null && exIds.contains(selected))
        ? selected
        : (exIds.isEmpty ? null : exIds.first);
    final loads = [
      for (final r in d.loads) if (r.exercise == sel) r.kg,
    ];
    final mech = d.jumps.where((j) => j.source == 'session').toList();
    final empty = rsi.isEmpty && jumps.isEmpty && ready.isEmpty;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(l.progressTitle, style: tDisplay),
          const SizedBox(height: 24),
          if (empty) AppCard(child: Text(l.noData, style: tBody)),
          if (jumps.isNotEmpty) ...[
            MiniChart(title: l.chartJump, values: jumps, decimals: 1),
            const SizedBox(height: 16),
          ],
          if (rsi.isNotEmpty) ...[
            MiniChart(title: l.chartRsi, values: rsi, decimals: 2),
            const SizedBox(height: 16),
          ],
          if (ready.isNotEmpty) ...[
            MiniChart(title: l.chartReadiness, values: ready),
            const SizedBox(height: 16),
            MiniChart(title: l.chartRpe, values: rpe),
            const SizedBox(height: 16),
          ],
          if (sel != null) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.chartLoads, style: tCaption),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final id in exIds)
                        ChoiceChip(
                          label: Text(exName(l, id)),
                          selected: id == sel,
                          onSelected: (_) => setState(() => selected = id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 120,
                    child: LineChart(
                      LineChartData(
                        minX: 0,
                        maxX: math.max(1, loads.length - 1).toDouble(),
                        minY: loads.reduce(math.min) - 1,
                        maxY: loads.reduce(math.max) + 1,
                        gridData: FlGridData(show: false),
                        titlesData: FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        lineTouchData: LineTouchData(enabled: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: [
                              for (var i = 0; i < loads.length; i++)
                                FlSpot(i.toDouble(), loads[i]),
                            ],
                            isCurved: false,
                            color: kMint,
                            barWidth: 3,
                            dotData: FlDotData(show: true),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(fmtKg(l, loads.last), style: tBodyBold),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.mechanicsTitle, style: tCaption),
                const SizedBox(height: 16),
                if (mech.isEmpty)
                  Text(l.noMechanics, style: tBody)
                else
                  MetricsRows(
                    SetMetrics(
                      jumps: [mech.last.cm],
                      contactS: mech.last.contact,
                      valgusDeg: mech.last.valgus,
                      symmetryPct: mech.last.symmetry,
                    ),
                    drop: mech.last.drop,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
