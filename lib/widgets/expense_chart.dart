import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../utils/constants.dart';

class ExpenseChart extends StatelessWidget {
  final int year;
  final int month;

  const ExpenseChart({super.key, required this.year, required this.month});

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final totals = provider.getCategoryTotals(year, month);
        if (totals.isEmpty) {
          return _buildEmptyState(context);
        }
        final sections = <PieChartSectionData>[];
        final legends = <_LegendItem>[];
        final total = totals.values.fold(0.0, (a, b) => a + b);

        totals.forEach((catId, amount) {
          final cat = provider.getCategoryById(catId);
          if (cat != null && amount > 0) {
            final pct = (amount / total * 100);
            sections.add(PieChartSectionData(
              value: amount,
              color: cat.color,
              title: '${pct.toStringAsFixed(0)}%',
              titleStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
              radius: 55,
              titlePositionPercentageOffset: 0.6,
            ));
            legends.add(_LegendItem(
              color: cat.color,
              label: cat.name,
              amount: amount,
              pct: pct,
            ));
          }
        });

        legends.sort((a, b) => b.amount.compareTo(a.amount));

        return Column(
          children: [
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: sections,
                  centerSpaceRadius: 40,
                  sectionsSpace: 3,
                  startDegreeOffset: -90,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ...legends.take(5).map((l) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: l.color,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l.label,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      Text(
                        '${l.pct.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: l.color,
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 200,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.pie_chart_outline,
              size: 60,
              color: isDark ? kSubtextDark : kSubtextLight,
            ),
            const SizedBox(height: 12),
            Text(
              'Aucune dépense ce mois',
              style: TextStyle(
                color: isDark ? kSubtextDark : kSubtextLight,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem {
  final Color color;
  final String label;
  final double amount;
  final double pct;

  _LegendItem({
    required this.color,
    required this.label,
    required this.amount,
    required this.pct,
  });
}

// ─── Monthly Bar Chart ─────────────────────────────────────────────────────
class MonthlyBarChart extends StatelessWidget {
  final int year;

  const MonthlyBarChart({super.key, required this.year});

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final data = <BarChartGroupData>[];
        double maxVal = 0;

        for (int m = 1; m <= 12; m++) {
          final total = provider.getTotalByMonth(year, m);
          if (total > maxVal) maxVal = total;
          data.add(BarChartGroupData(
            x: m,
            barRods: [
              BarChartRodData(
                toY: total,
                width: 14,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                gradient: const LinearGradient(
                  colors: [kPrimaryColor, Color(0xFF9A62FF)],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ],
          ));
        }

        return SizedBox(
          height: 220,
          child: BarChart(
            BarChartData(
              maxY: maxVal == 0 ? 100 : maxVal * 1.2,
              barGroups: data,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: Colors.grey.withOpacity(0.15),
                  strokeWidth: 1,
                ),
              ),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      const months = [
                        'J', 'F', 'M', 'A', 'M', 'J',
                        'J', 'A', 'S', 'O', 'N', 'D'
                      ];
                      final idx = value.toInt() - 1;
                      if (idx < 0 || idx >= 12) return const SizedBox();
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          months[idx],
                          style: const TextStyle(fontSize: 11),
                        ),
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  tooltipPadding: const EdgeInsets.all(8),
                  tooltipMargin: 8,
                  getTooltipItem: (group, gIdx, rod, rIdx) {
                    final mNames = kMonths;
                    return BarTooltipItem(
                      '${mNames[group.x - 1]}\n${rod.toY.toStringAsFixed(0)} ${provider.currencySymbol}',
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─── Weekly Line Chart ──────────────────────────────────────────────────────
class WeeklyLineChart extends StatelessWidget {
  const WeeklyLineChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final now = DateTime.now();
        final spots = <FlSpot>[];
        double maxVal = 0;

        for (int i = 6; i >= 0; i--) {
          final day = now.subtract(Duration(days: i));
          final total = provider.expenses
              .where((e) =>
                  e.date.year == day.year &&
                  e.date.month == day.month &&
                  e.date.day == day.day)
              .fold(0.0, (sum, e) => sum + e.amount);
          spots.add(FlSpot((6 - i).toDouble(), total));
          if (total > maxVal) maxVal = total;
        }

        return SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              maxY: maxVal == 0 ? 100 : maxVal * 1.3,
              minY: 0,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: Colors.grey.withOpacity(0.15),
                  strokeWidth: 1,
                ),
              ),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final day = now.subtract(
                          Duration(days: 6 - value.toInt()));
                      const dayNames = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          dayNames[(day.weekday - 1) % 7],
                          style: const TextStyle(fontSize: 11),
                        ),
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  curveSmoothness: 0.3,
                  color: kPrimaryColor,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, pct, bar, idx) =>
                        FlDotCirclePainter(
                      radius: 4,
                      color: kPrimaryColor,
                      strokeWidth: 2,
                      strokeColor: Colors.white,
                    ),
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [
                        kPrimaryColor.withOpacity(0.3),
                        kPrimaryColor.withOpacity(0.0),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  tooltipPadding: const EdgeInsets.all(8),
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      return LineTooltipItem(
                        '${spot.y.toStringAsFixed(0)} ${provider.currencySymbol}',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    }).toList();
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
