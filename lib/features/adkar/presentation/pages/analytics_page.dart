// lib/features/adkar/presentation/pages/analytics_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../service_locator.dart';
import '../bloc/alanytics/analytics_bloc.dart';

enum ChartType { bar, pie, line }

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

class _AnalyticsViewState extends State<_AnalyticsView>
    with SingleTickerProviderStateMixin {
  final ranges = const [
    AnalyticsRange.today,
    AnalyticsRange.week,
    AnalyticsRange.month,
    AnalyticsRange.year,
  ];
  AnalyticsRange selectedRange = AnalyticsRange.today;
  ChartType selectedChartType = ChartType.bar;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'Analytics',
          style: GoogleFonts.amiri(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        backgroundColor: theme.colorScheme.primary,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Elegant background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  theme.scaffoldBackgroundColor.withOpacity(0.8),
                  theme.scaffoldBackgroundColor,
                ],
              ),
            ),
          ),
          RefreshIndicator(
            onRefresh: () async {
              context.read<AnalyticsBloc>().add(LoadAnalytics(selectedRange));
            },
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 120, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Remembrance Journey',
                            style: GoogleFonts.amiri(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Track your progress and stay motivated',
                            style: GoogleFonts.amiri(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Range selection
                          Wrap(
                            spacing: 8,
                            children:
                                AnalyticsRange.values.map((r) {
                                  final label = switch (r) {
                                    AnalyticsRange.today => 'Today',
                                    AnalyticsRange.week => 'Week',
                                    AnalyticsRange.month => 'Month',
                                    AnalyticsRange.year => 'Year',
                                  };
                                  final isSel = selectedRange == r;
                                  return ChoiceChip(
                                    label: Text(
                                      label,
                                      style: GoogleFonts.amiri(),
                                    ),
                                    selected: isSel,
                                    onSelected: (_) {
                                      setState(() => selectedRange = r);
                                      context.read<AnalyticsBloc>().add(
                                        LoadAnalytics(r),
                                      );
                                      _animationController.forward(from: 0.0);
                                    },
                                  );
                                }).toList(),
                          ),
                          const SizedBox(height: 16),
                          // Chart type selection
                          Wrap(
                            spacing: 8,
                            children:
                                ChartType.values.map((type) {
                                  final label = type.name.toUpperCase();
                                  final isSel = selectedChartType == type;
                                  return ChoiceChip(
                                    label: Text(
                                      label,
                                      style: GoogleFonts.amiri(),
                                    ),
                                    selected: isSel,
                                    onSelected: (_) {
                                      setState(() => selectedChartType = type);
                                      _animationController.forward(from: 0.0);
                                    },
                                  );
                                }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: BlocBuilder<AnalyticsBloc, AnalyticsState>(
                    builder: (context, state) {
                      if (state.loading) {
                        return const SliverToBoxAdapter(
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      if (state.countsByZikrId.isEmpty) {
                        return const SliverToBoxAdapter(
                          child: Center(
                            child: Text('No readings in this range.'),
                          ),
                        );
                      }
                      final entries =
                          state.countsByZikrId.entries.toList()
                            ..sort((a, b) => b.value.compareTo(a.value));
                      final total = entries.fold<int>(
                        0,
                        (sum, e) => sum + e.value,
                      );

                      return SliverToBoxAdapter(
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Card(
                                elevation: 4,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: SizedBox(
                                    height: 300,
                                    child: _buildChart(entries, total),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                'Total Counts: $total',
                                style: GoogleFonts.amiri(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildLegend(entries),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(List<MapEntry<String, int>> entries, int total) {
    switch (selectedChartType) {
      case ChartType.bar:
        return _buildBarChart(entries);
      case ChartType.pie:
        return _buildPieChart(entries, total);
      case ChartType.line:
        // Assuming we have time-series data; for demo, using cumulative as line
        return _buildLineChart(entries);
    }
  }

  Widget _buildBarChart(List<MapEntry<String, int>> entries) {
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

    return BarChart(
      BarChartData(
        gridData: FlGridData(show: true, drawVerticalLine: false),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, meta) {
                final idx = v.toInt();
                if (idx < 0 || idx >= entries.length) return const SizedBox();
                final id = entries[idx].key.substring(0, 4);
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(id, style: GoogleFonts.amiri(fontSize: 12)),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 32),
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
    );
  }

  Widget _buildPieChart(List<MapEntry<String, int>> entries, int total) {
    final sections =
        entries.map((e) {
          final percentage = (e.value / total) * 100;
          return PieChartSectionData(
            color: _colorForId(e.key),
            value: e.value.toDouble(),
            title: '${percentage.toStringAsFixed(1)}%',
            radius: 100,
            titleStyle: GoogleFonts.amiri(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        }).toList();

    return PieChart(
      PieChartData(sections: sections, centerSpaceRadius: 40, sectionsSpace: 2),
    );
  }

  Widget _buildLineChart(List<MapEntry<String, int>> entries) {
    // For demonstration, plotting counts as points on a line; in real, use time-series
    final spots =
        entries.asMap().entries.map((e) {
          return FlSpot(e.key.toDouble(), e.value.value.toDouble());
        }).toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true),
        titlesData: FlTitlesData(show: true),
        borderData: FlBorderData(show: true),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Theme.of(context).colorScheme.primary,
            dotData: FlDotData(show: true),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(List<MapEntry<String, int>> entries) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children:
          entries.map((e) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _colorForId(e.key),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${e.key.substring(0, 4)}: ${e.value}',
                  style: GoogleFonts.amiri(fontSize: 14),
                ),
              ],
            );
          }).toList(),
    );
  }
}

Color _colorForId(String id) {
  final seed = id.codeUnits.fold<int>(0, (p, e) => (p + e) % 360);
  final h = (seed % 360).toDouble();
  return HSVColor.fromAHSV(1, h, 0.45, 0.90).toColor();
}
