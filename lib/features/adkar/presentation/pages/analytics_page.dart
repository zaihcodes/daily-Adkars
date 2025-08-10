// lib/features/adkar/presentation/pages/analytics_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../service_locator.dart';
import '../bloc/analytics_bloc.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (_) =>
              getIt<AnalyticsBloc>()
                ..add(const LoadAnalytics(AnalyticsRange.today)),
      child: const _AnalyticsView(),
    );
  }
}

class _AnalyticsView extends StatefulWidget {
  const _AnalyticsView({super.key});

  @override
  State<_AnalyticsView> createState() => _AnalyticsViewState();
}

class _AnalyticsViewState extends State<_AnalyticsView> {
  final ranges = const [
    AnalyticsRange.today,
    AnalyticsRange.week,
    AnalyticsRange.month,
    AnalyticsRange.year,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RangeChips(
              onChanged:
                  (r) => context.read<AnalyticsBloc>().add(LoadAnalytics(r)),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<AnalyticsBloc, AnalyticsState>(
                builder: (context, state) {
                  if (state.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.countsByZikrId.isEmpty) {
                    return const Center(
                      child: Text('No readings in this range.'),
                    );
                  }
                  final entries =
                      state.countsByZikrId.entries.toList()
                        ..sort((a, b) => b.value.compareTo(a.value));

                  // Assign colors deterministically per Zikr ID
                  final barGroups = <BarChartGroupData>[];
                  int x = 0;
                  for (final e in entries) {
                    final color = _colorForId(e.key);
                    barGroups.add(
                      BarChartGroupData(
                        x: x++,
                        barRods: [
                          BarChartRodData(
                            toY: e.value.toDouble(),
                            width: 18,
                            borderRadius: BorderRadius.circular(6),
                            color: color,
                          ),
                        ],
                      ),
                    );
                  }

                  return Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: BarChart(
                        BarChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                          ),
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (v, meta) {
                                  final idx = v.toInt();
                                  if (idx < 0 || idx >= entries.length)
                                    return const SizedBox();
                                  final id = entries[idx].key.substring(
                                    0,
                                    4,
                                  ); // short label from ID
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      id,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  );
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 32,
                              ),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups: barGroups,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            _Legend(),
          ],
        ),
      ),
    );
  }
}

class _RangeChips extends StatefulWidget {
  final ValueChanged<AnalyticsRange> onChanged;
  const _RangeChips({required this.onChanged});
  @override
  State<_RangeChips> createState() => _RangeChipsState();
}

class _RangeChipsState extends State<_RangeChips> {
  AnalyticsRange selected = AnalyticsRange.today;
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children:
          AnalyticsRange.values.map((r) {
            final label = switch (r) {
              AnalyticsRange.today => 'Today',
              AnalyticsRange.week => 'Week',
              AnalyticsRange.month => 'Month',
              AnalyticsRange.year => 'Year',
            };
            final isSel = selected == r;
            return ChoiceChip(
              label: Text(label),
              selected: isSel,
              onSelected: (_) {
                setState(() => selected = r);
                widget.onChanged(r);
              },
            );
          }).toList(),
    );
  }
}

class _Legend extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // This is a simple hint explaining X-axis labels (first 4 chars of ID).
    return Row(
      children: const [
        Icon(Icons.info_outline, size: 16),
        SizedBox(width: 6),
        Expanded(
          child: Text(
            'Each bar represents a Zikr (label shows first 4 chars of its ID).',
          ),
        ),
      ],
    );
  }
}

Color _colorForId(String id) {
  // Stable pseudo-random palette from the ID hash
  final seed = id.codeUnits.fold<int>(0, (p, e) => (p + e) % 360);
  final h = (seed % 360).toDouble();
  // Convert H to a pleasant color; quick HSL-to-RGB approximation via HSVColor
  return HSVColor.fromAHSV(1, h, 0.45, 0.90).toColor();
}
