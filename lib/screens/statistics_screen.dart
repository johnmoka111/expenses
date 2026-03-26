import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/expense_chart.dart';
import 'package:animate_do/animate_do.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Statistiques',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? kCardDark : kCardLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButton<int>(
                    value: _selectedYear,
                    underline: const SizedBox(),
                    isDense: true,
                    items: List.generate(5, (i) {
                      final y = DateTime.now().year - i;
                      return DropdownMenuItem(
                        value: y,
                        child: Text('$y'),
                      );
                    }),
                    onChanged: (y) {
                      if (y != null) setState(() => _selectedYear = y);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: isDark ? kCardDark : kCardLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: kPrimaryColor,
                borderRadius: BorderRadius.circular(14),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: isDark ? kSubtextDark : kSubtextLight,
              indicatorSize: TabBarIndicatorSize.tab,
              dividerHeight: 0,
              tabs: const [
                Tab(text: 'Mensuel'),
                Tab(text: 'Catégories'),
                Tab(text: 'Moyenne'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _MonthlyTab(year: _selectedYear),
                _CategoryTab(year: _selectedYear),
                _AverageTab(year: _selectedYear),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Monthly Tab ─────────────────────────────────────────────────────────────
class _MonthlyTab extends StatelessWidget {
  final int year;
  const _MonthlyTab({required this.year});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            FadeInDown(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? kCardDark : kCardLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Évolution mensuelle',
                      style: TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    MonthlyBarChart(year: year),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FadeInLeft(
              child: const Text(
                'Comparaison mois par mois',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ),
            const SizedBox(height: 12),
            ...List.generate(12, (i) {
              final m = i + 1;
              final total = provider.getTotalByMonth(year, m);
              final prevTotal =
                  provider.getTotalByMonth(year, m == 1 ? 12 : m - 1);
              final diff = total - prevTotal;
              final isUp = diff > 0;

              return FadeInUp(
                delay: Duration(milliseconds: i * 50),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? kCardDark : kCardLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 70,
                        child: Text(
                          kMonths[i].substring(0, 3),
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          formatAmount(total, provider.currencySymbol),
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      if (total > 0 && prevTotal > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: (isUp
                                    ? kAccentColor
                                    : const Color(0xFF43E97B))
                                .withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isUp
                                    ? Icons.arrow_upward
                                    : Icons.arrow_downward,
                                size: 12,
                                color: isUp
                                    ? kAccentColor
                                    : const Color(0xFF43E97B),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${((diff / (prevTotal == 0 ? 1 : prevTotal)) * 100).abs().toStringAsFixed(0)}%',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isUp
                                      ? kAccentColor
                                      : const Color(0xFF43E97B),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 80),
          ],
        );
      },
    );
  }
}

// ─── Category Tab ────────────────────────────────────────────────────────────
class _CategoryTab extends StatelessWidget {
  final int year;
  const _CategoryTab({required this.year});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();

    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final totals = provider.getCategoryTotals(
          now.year == year ? year : year,
          now.year == year ? now.month : 12,
        );
        final grandTotal = totals.values.fold(0.0, (a, b) => a + b);

        final sortedEntries = totals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            FadeInDown(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? kCardDark : kCardLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ExpenseChart(
                  year: now.year == year ? year : year,
                  month: now.year == year ? now.month : 12,
                ),
              ),
            ),
            const SizedBox(height: 20),
            FadeInLeft(
              child: const Text(
                'Détail par catégorie',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ),
            const SizedBox(height: 12),
            ...sortedEntries.asMap().entries.map((item) {
              final index = item.key;
              final entry = item.value;
              final cat = provider.getCategoryById(entry.key);
              if (cat == null) return const SizedBox();
              final pct = grandTotal == 0 ? 0.0 : entry.value / grandTotal;

              return FadeInUp(
                delay: Duration(milliseconds: index * 100),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? kCardDark : kCardLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: cat.color.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(cat.icon,
                                color: cat.color, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              cat.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                formatAmount(
                                    entry.value, provider.currencySymbol),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14),
                              ),
                              Text(
                                '${(pct * 100).toStringAsFixed(1)}%',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: isDark
                                        ? kSubtextDark
                                        : kSubtextLight),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: pct,
                          minHeight: 6,
                          backgroundColor: cat.color.withOpacity(0.1),
                          valueColor:
                              AlwaysStoppedAnimation(cat.color),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 80),
          ],
        );
      },
    );
  }
}

// ─── Average Tab ─────────────────────────────────────────────────────────────
class _AverageTab extends StatelessWidget {
  final int year;
  const _AverageTab({required this.year});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final now = DateTime.now();
        final monthExpenses =
            provider.getExpensesByMonth(year, now.month);
        final monthTotal =
            monthExpenses.fold(0.0, (s, e) => s + e.amount);
        final daysInMonth =
            DateTime(year, now.month + 1, 0).day;
        final dailyAvg = daysInMonth == 0
            ? 0.0
            : monthTotal / (now.year == year ? now.day : daysInMonth);
        final weeklyAvg = dailyAvg * 7;

        // Active months
        int activeMonths = 0;
        double yearTotal = 0;
        for (int m = 1; m <= 12; m++) {
          final t = provider.getTotalByMonth(year, m);
          if (t > 0) {
            activeMonths++;
            yearTotal += t;
          }
        }
        final monthlyAvg =
            activeMonths == 0 ? 0.0 : yearTotal / activeMonths;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? kCardDark : kCardLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Dépenses quotidiennes (7 derniers jours)',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 16),
                  const WeeklyLineChart(),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _AvgCard(
              icon: Icons.today_rounded,
              title: 'Moyenne / jour',
              value: formatAmount(dailyAvg, provider.currencySymbol),
              color: const Color(0xFF43E97B),
            ),
            _AvgCard(
              icon: Icons.view_week_rounded,
              title: 'Moyenne / semaine',
              value: formatAmount(weeklyAvg, provider.currencySymbol),
              color: const Color(0xFFFFB347),
            ),
            _AvgCard(
              icon: Icons.calendar_month_rounded,
              title: 'Moyenne / mois ($year)',
              value: formatAmount(monthlyAvg, provider.currencySymbol),
              color: kPrimaryColor,
            ),
            _AvgCard(
              icon: Icons.functions_rounded,
              title: 'Total $year',
              value: formatAmount(yearTotal, provider.currencySymbol),
              color: kAccentColor,
            ),
            const SizedBox(height: 20),
            const Text(
              'Conseils',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
            const SizedBox(height: 12),
            _TipCard(
              emoji: '💡',
              text:
                  'Fixez un budget mensuel dans les paramètres pour suivre vos dépenses plus efficacement.',
            ),
            _TipCard(
              emoji: '📊',
              text:
                  'Catégorisez toutes vos dépenses pour identifier où va votre argent.',
            ),
            _TipCard(
              emoji: '🎯',
              text:
                  'Définissez des objectifs d\'épargne pour rester motivé !',
            ),
            const SizedBox(height: 80),
          ],
        );
      },
    );
  }
}

class _AvgCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _AvgCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? kCardDark : kCardLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(title,
                style: const TextStyle(fontSize: 14)),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final IconData icon;
  final String text;

  const _TipCard({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? kCardDark : kCardLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: kPrimaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
