import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../data/providers/transaction_provider.dart';
import '../../shared/widgets/main_background.dart';
import '../../shared/widgets/premium_card.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  String _periodFilter = 'Monthly';
  int _donutTouchedIndex = -1;

  // Palette for donut segments — distinguishable but muted to stay premium
  static const _categoryColors = [
    Color(0xFF4A9EFF), // electric blue   — primary accent
    Color(0xFF4ECDC4), // muted teal      — calm contrast
    Color(0xFF7B68EE), // slate purple    — soft depth
    Color(0xFF48BB78), // emerald muted   — income-safe green
    Color(0xFFED8936), // amber muted     — warm contrast
    Color(0xFFFC8181), // salmon soft     — expense-safe red
    Color(0xFF68D391), // mint            — fresh accent
  ];

  static const _categoryIcons = {
    'Food & Dining': Icons.fastfood,
    'Transportation': Icons.directions_car,
    'Entertainment': Icons.movie,
    'Healthcare': Icons.local_hospital,
    'Household': Icons.home,
    'Education': Icons.school,
    'Others': Icons.category_outlined,
  };

  /// Generate FlSpots from real transaction data.
  /// Weekly  → 7 days (index 0=oldest, 6=today), each spot = daily expense
  /// Monthly → 4 weeks (index 0=oldest, 3=latest), each spot = weekly expense
  /// Daily   → 6 four-hour buckets today
  List<FlSpot> _buildSpots(TransactionProvider provider) {
    final expenses =
        provider
            .transactionsByPeriod(_periodFilter)
            .where((tx) => tx.type == 'expense')
            .toList();
    final now = DateTime.now();

    if (_periodFilter == 'Weekly') {
      return List.generate(7, (i) {
        final day = now.subtract(Duration(days: 6 - i));
        final total = expenses
            .where(
              (tx) =>
                  tx.date.year == day.year &&
                  tx.date.month == day.month &&
                  tx.date.day == day.day,
            )
            .fold(0.0, (s, tx) => s + tx.amount);
        return FlSpot(i.toDouble(), total);
      });
    } else if (_periodFilter == 'Monthly') {
      return List.generate(4, (w) {
        final weekEnd = now.subtract(Duration(days: (3 - w) * 7));
        final weekStart = weekEnd.subtract(const Duration(days: 7));
        final total = expenses
            .where(
              (tx) => tx.date.isAfter(weekStart) && tx.date.isBefore(weekEnd),
            )
            .fold(0.0, (s, tx) => s + tx.amount);
        return FlSpot(w.toDouble(), total);
      });
    } else {
      // Daily — 6 × 4-hour buckets
      return List.generate(6, (i) {
        final total = expenses
            .where((tx) {
              final localDate = tx.date.toLocal();
              return localDate.year == now.year &&
                  localDate.month == now.month &&
                  localDate.day == now.day &&
                  localDate.hour >= i * 4 &&
                  localDate.hour < (i + 1) * 4;
            })
            .fold(0.0, (s, tx) => s + tx.amount);
        return FlSpot(i.toDouble(), total);
      });
    }
  }

  List<String> _bottomLabels() {
    final now = DateTime.now();
    if (_periodFilter == 'Weekly') {
      return List.generate(7, (i) {
        final day = now.subtract(Duration(days: 6 - i));
        return DateFormat('E').format(day); // Mon, Tue…
      });
    } else if (_periodFilter == 'Monthly') {
      return List.generate(4, (w) {
        final weekEnd = now.subtract(Duration(days: (3 - w) * 7));
        return DateFormat('d/M').format(weekEnd);
      });
    } else {
      return ['0h', '4h', '8h', '12h', '16h', '20h'];
    }
  }

  Widget _buildFilterPill(String title) {
    final isSelected = _periodFilter == title;
    return GestureDetector(
      onTap: () => setState(() => _periodFilter = title),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? AppColors.accentBlue
                  : AppColors.bgCard.withValues(alpha: 0.60),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.accentBlue : AppColors.border,
          ),
        ),
        child: Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, _) {
        final totalExpense = provider.totalExpenseByPeriod(_periodFilter);
        final breakdown = provider.categoryBreakdown(_periodFilter);
        final spots = _buildSpots(provider);
        final labels = _bottomLabels();
        final fmt = NumberFormat('#,###', 'id_ID');
        final maxY =
            spots.isEmpty
                ? 100000.0
                : (spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) * 1.3)
                    .clamp(1000.0, double.infinity);

        return MainBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Text(
                'Statistics',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              centerTitle: true,
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Period Filters ───────────────────────────────────────
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterPill('Daily'),
                          _buildFilterPill('Weekly'),
                          _buildFilterPill('Monthly'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // ── Total Spending Header ────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Spending',
                              style: Theme.of(
                                context,
                              ).textTheme.labelSmall?.copyWith(
                                color: AppColors.textSecondary,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _periodFilter == 'Daily'
                                  ? 'Today'
                                  : _periodFilter == 'Weekly'
                                  ? 'Last 7 days'
                                  : 'Last 30 days',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: AppColors.textCaption),
                            ),
                          ],
                        ),
                        Text(
                          'Rp ${fmt.format(totalExpense)}',
                          style: Theme.of(
                            context,
                          ).textTheme.headlineMedium?.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),

                    // ── Line Chart ───────────────────────────────────────────
                    if (spots.every((s) => s.y == 0))
                      _buildEmptyChart(context)
                    else
                      SizedBox(
                        height: 260,
                        child: LineChart(
                          LineChartData(
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              horizontalInterval: maxY / 4,
                              getDrawingHorizontalLine:
                                  (_) => FlLine(
                                    color: AppColors.border.withValues(
                                      alpha: 0.5,
                                    ),
                                    strokeWidth: 1,
                                  ),
                            ),
                            titlesData: FlTitlesData(
                              show: true,
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              leftTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 28,
                                  interval: 1,
                                  getTitlesWidget: (value, meta) {
                                    final idx = value.toInt();
                                    if (idx < 0 || idx >= labels.length) {
                                      return const SizedBox.shrink();
                                    }
                                    return SideTitleWidget(
                                      axisSide: meta.axisSide,
                                      child: Text(
                                        labels[idx],
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 11,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            minX: 0,
                            maxX: (spots.length - 1).toDouble(),
                            minY: 0,
                            maxY: maxY,
                            lineBarsData: [
                              LineChartBarData(
                                spots: spots,
                                isCurved: true,
                                curveSmoothness: 0.35,
                                color: AppColors.accentBlue,
                                barWidth: 2.5,
                                isStrokeCapRound: true,
                                shadow: Shadow(
                                  color: AppColors.accentBlue.withValues(
                                    alpha: 0.40,
                                  ),
                                  blurRadius: 10,
                                ),
                                // ── Glowing dots ──────────────────────────────
                                dotData: FlDotData(
                                  show: true,
                                  getDotPainter:
                                      (spot, pct, bar, idx) =>
                                          FlDotCirclePainter(
                                            radius: 4,
                                            color: AppColors.accentBlue,
                                            strokeWidth: 2,
                                            strokeColor: AppColors.accentBlue
                                                .withValues(alpha: 0.35),
                                          ),
                                ),
                                // ── Gradient area fill ────────────────────────
                                belowBarData: BarAreaData(
                                  show: true,
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.accentBlue.withValues(
                                        alpha: 0.30,
                                      ),
                                      AppColors.accentBlue.withValues(
                                        alpha: 0.08,
                                      ),
                                      Colors.transparent,
                                    ],
                                    stops: const [0.0, 0.5, 1.0],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                ),
                              ),
                            ],
                            lineTouchData: LineTouchData(
                              touchTooltipData: LineTouchTooltipData(
                                getTooltipItems:
                                    (spots) =>
                                        spots
                                            .map(
                                              (s) => LineTooltipItem(
                                                'Rp ${fmt.format(s.y)}',
                                                const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            )
                                            .toList(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 40),

                    // ── Donut + Category Breakdown ────────────────────────────
                    Text(
                      'Spending by Category',
                      style: Theme.of(
                        context,
                      ).textTheme.titleMedium?.copyWith(letterSpacing: 0.2),
                    ),
                    const SizedBox(height: 20),
                    if (breakdown.isEmpty)
                      _buildEmptyCategoryState(context)
                    else
                      _buildDonutSection(context, breakdown, totalExpense, fmt),
                    const SizedBox(height: 24),

                    // ── Category List ─────────────────────────────────────────
                    if (breakdown.isNotEmpty)
                      ...() {
                        final entries = breakdown.entries.toList();
                        return List.generate(entries.length, (i) {
                          return _buildCategoryItem(
                            context,
                            entries[i].key,
                            entries[i].value,
                            totalExpense,
                            _categoryColors[i % _categoryColors.length],
                          );
                        });
                      }(),
                    _buildEmotionalPatternSection(context, provider),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDonutSection(
    BuildContext context,
    Map<String, double> breakdown,
    double totalExpense,
    NumberFormat fmt,
  ) {
    final entries = breakdown.entries.toList();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // ── Donut ─────────────────────────────────────────────────────────
        SizedBox(
          height: 180,
          width: 180,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sections: List.generate(entries.length, (i) {
                    final isTouched = i == _donutTouchedIndex;
                    final e = entries[i];
                    final pct =
                        totalExpense > 0 ? e.value / totalExpense * 100 : 0.0;
                    final color = _categoryColors[i % _categoryColors.length];
                    return PieChartSectionData(
                      value: e.value,
                      color: color.withValues(alpha: isTouched ? 1.0 : 0.85),
                      radius: isTouched ? 52 : 44,
                      title: '${pct.toStringAsFixed(0)}%',
                      titleStyle: TextStyle(
                        fontSize: isTouched ? 12 : 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );
                  }),
                  centerSpaceRadius: 48,
                  sectionsSpace: 2,
                  pieTouchData: PieTouchData(
                    touchCallback: (evt, resp) {
                      setState(() {
                        if (resp == null || resp.touchedSection == null) {
                          _donutTouchedIndex = -1;
                        } else {
                          _donutTouchedIndex =
                              resp.touchedSection!.touchedSectionIndex;
                        }
                      });
                    },
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Total',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textCaption,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Rp\n${fmt.format(totalExpense)}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        // ── Legend ────────────────────────────────────────────────────────
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(entries.length, (i) {
              final color = _categoryColors[i % _categoryColors.length];
              final pct =
                  totalExpense > 0
                      ? entries[i].value / totalExpense * 100
                      : 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        entries[i].key,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${pct.toStringAsFixed(1)}%',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyChart(BuildContext context) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: AppColors.bgCard.withValues(alpha: 0.30),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorderSubtle),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.show_chart_rounded,
              size: 44,
              color: AppColors.accentBlue.withValues(alpha: 0.25),
            ),
            const SizedBox(height: 12),
            Text(
              'Nothing to show yet',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              'Add an expense to see your spending trend',
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: AppColors.textCaption),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCategoryState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.donut_large_outlined,
              size: 44,
              color: AppColors.accentBlue.withValues(alpha: 0.25),
            ),
            const SizedBox(height: 12),
            Text(
              'No categories yet',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              'Your spending breakdown will appear here',
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: AppColors.textCaption),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItem(
    BuildContext context,
    String name,
    double amount,
    double total,
    Color accentColor,
  ) {
    final icon = _categoryIcons[name] ?? Icons.category_outlined;
    final pct = total > 0 ? (amount / total * 100) : 0.0;
    final fmt = NumberFormat('#,###', 'id_ID');
    final barWidth = total > 0 ? (amount / total).clamp(0.0, 1.0) : 0.0;

    return PremiumCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accentColor, size: 17),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(letterSpacing: 0.1),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Rp ${fmt.format(amount)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    '${pct.toStringAsFixed(1)}%',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textCaption,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Mini progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: barWidth,
              minHeight: 3,
              backgroundColor: accentColor.withValues(alpha: 0.10),
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmotionalPatternSection(
    BuildContext context,
    TransactionProvider provider,
  ) {
    if (provider.moodTaggedCount < 3) return const SizedBox.shrink();

    final moodPatterns = provider.getMoodPattern();
    if (moodPatterns.isEmpty) return const SizedBox.shrink();

    final fmt = NumberFormat('#,###', 'id_ID');
    final moodLabels = {
      '😊': 'Happy',
      '😐': 'Neutral',
      '😔': 'Low',
      '😤': 'Stressed',
      '🤩': 'Excited',
    };

    final highestMoodEntry = moodPatterns.entries.first;
    final highestMoodLabel = moodLabels[highestMoodEntry.key] ?? 'Unknown';
    final observationText = 'You tend to spend more when $highestMoodLabel';
    final maxVal = moodPatterns.values.reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 40),
        Text(
          'Emotional Pattern',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(letterSpacing: 0.2),
        ),
        const SizedBox(height: 8),
        Text(
          observationText,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.textHeader,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 20),
        ...moodPatterns.entries.map((entry) {
          final emoji = entry.key;
          final avgSpend = entry.value;
          final label = moodLabels[emoji] ?? 'Unknown';
          final barWidth =
              maxVal > 0 ? (avgSpend / maxVal).clamp(0.0, 1.0) : 0.0;

          return PremiumCard(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.accentBlue.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 18)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Average Spending',
                            style: Theme.of(
                              context,
                            ).textTheme.labelSmall?.copyWith(
                              color: AppColors.textCaption,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Rp ${fmt.format(avgSpend)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: barWidth,
                    minHeight: 4,
                    backgroundColor: AppColors.accentBlue.withValues(
                      alpha: 0.06,
                    ),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.accentBlue,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
