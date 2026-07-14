import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/transaction_model.dart';
import '../../data/providers/transaction_provider.dart';
import '../../shared/widgets/main_background.dart';
import '../../shared/widgets/premium_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _typeFilter = 'All';
  String _periodFilter = 'Monthly';

  static const _categoryIcons = {
    'Food & Dining': Icons.fastfood,
    'Transportation': Icons.directions_car,
    'Entertainment': Icons.movie,
    'Healthcare': Icons.local_hospital,
    'Household': Icons.home,
    'Education': Icons.school,
    'Others': Icons.category_outlined,
  };

  List<TransactionModel> _applyFilters(List<TransactionModel> all) {
    final now = DateTime.now();
    DateTime since;
    switch (_periodFilter) {
      case 'Daily':
        since = DateTime(now.year, now.month, now.day);
        break;
      case 'Weekly':
        since = now.subtract(const Duration(days: 7));
        break;
      default:
        since = now.subtract(const Duration(days: 30));
    }

    return all.where((tx) {
      final inPeriod = tx.date.isAfter(since) ||
          (tx.date.year == since.year &&
              tx.date.month == since.month &&
              tx.date.day == since.day);
      final matchType = _typeFilter == 'All' ||
          (_typeFilter == 'Income' && tx.type == 'income') ||
          (_typeFilter == 'Expense' && tx.type == 'expense');
      return inPeriod && matchType;
    }).toList();
  }

  Map<String, List<TransactionModel>> _groupByDate(
      List<TransactionModel> txs) {
    final map = <String, List<TransactionModel>>{};
    for (final tx in txs) {
      final key = DateFormat('dd MMM yyyy').format(tx.date);
      map.putIfAbsent(key, () => []).add(tx);
    }
    return map;
  }

  Widget _buildFilterPill(
      String title, String current, VoidCallback onTap) {
    final isSelected = current == title;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.accentBlue
              : AppColors.bgCard.withValues(alpha: 0.60),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isSelected ? AppColors.accentBlue : AppColors.border),
        ),
        child: Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontWeight:
                    isSelected ? FontWeight.bold : FontWeight.normal,
              ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, _) {
        final filtered = _applyFilters(provider.transactions);
        final grouped = _groupByDate(filtered);

        final totalIncome = filtered
            .where((tx) => tx.type == 'income')
            .fold(0.0, (s, tx) => s + tx.amount);
        final totalExpense = filtered
            .where((tx) => tx.type == 'expense')
            .fold(0.0, (s, tx) => s + tx.amount);
        final fmt = NumberFormat('#,###', 'id_ID');

        return MainBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Text('Transaction History',
                  style: Theme.of(context).textTheme.headlineMedium),
              centerTitle: true,
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Type Filters ─────────────────────────────────────────
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(children: [
                        _buildFilterPill('All', _typeFilter,
                            () => setState(() => _typeFilter = 'All')),
                        _buildFilterPill('Expense', _typeFilter,
                            () => setState(() => _typeFilter = 'Expense')),
                        _buildFilterPill('Income', _typeFilter,
                            () => setState(() => _typeFilter = 'Income')),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    // ── Period Filters ───────────────────────────────────────
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(children: [
                        _buildFilterPill('Daily', _periodFilter,
                            () => setState(() => _periodFilter = 'Daily')),
                        _buildFilterPill('Weekly', _periodFilter,
                            () => setState(() => _periodFilter = 'Weekly')),
                        _buildFilterPill('Monthly', _periodFilter,
                            () => setState(() => _periodFilter = 'Monthly')),
                      ]),
                    ),
                    const SizedBox(height: 28),

                    // ── Summary Card ─────────────────────────────────────────
                    PremiumCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 22),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Total Income',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall),
                                const SizedBox(height: 8),
                                Text(
                                  '+ Rp ${fmt.format(totalIncome)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                        color: AppColors.accentGreen,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                              width: 1,
                              height: 40,
                              color: AppColors.border),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Total Expense',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall),
                                const SizedBox(height: 8),
                                Text(
                                  '- Rp ${fmt.format(totalExpense)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                        color: AppColors.accentRed,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    // ── Transaction List or Empty ────────────────────────────
                    if (filtered.isEmpty)
                      _buildEmptyState(context)
                    else
                      ...grouped.entries.map((entry) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 12),
                                child: Text(
                                  entry.key,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.3,
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                              ),
                              ...entry.value.map(
                                  (tx) => _buildTransactionCard(context, tx)),
                              const SizedBox(height: 8),
                            ],
                          )),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.receipt_long_outlined,
                size: 48,
                color: AppColors.textCaption.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              'No transactions found',
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 6),
            Text(
              'Try adjusting the filter or add a new transaction',
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: AppColors.textCaption),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionCard(
      BuildContext context, TransactionModel tx) {
    final isIncome = tx.type == 'income';
    final amountColor =
        isIncome ? AppColors.accentGreen : AppColors.accentRed;
    final sign = isIncome ? '+' : '-';
    final icon =
        _categoryIcons[tx.category] ?? Icons.category_outlined;

    return PremiumCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.bgCard.withValues(alpha: 0.80),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.textHeader, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.name,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(letterSpacing: 0.1),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.accentBlue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tx.category,
                        style: const TextStyle(
                          color: AppColors.accentBlue,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat('HH:mm').format(tx.date),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$sign Rp ${NumberFormat('#,###', 'id_ID').format(tx.amount)}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: amountColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
              ),
              if (tx.mood != null) ...[
                const SizedBox(height: 5),
                Text(
                  tx.mood!,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
