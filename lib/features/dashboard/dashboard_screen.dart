import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/transaction_model.dart';
import '../../data/providers/transaction_provider.dart';
import '../history/history_screen.dart';
import '../statistics/statistics_screen.dart';
import '../profile/profile_screen.dart';
import '../../shared/widgets/main_background.dart';
import '../../shared/widgets/premium_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return MainBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body:
            [
              _buildDashboardContent(context),
              const HistoryScreen(),
              const StatisticsScreen(),
              const ProfileScreen(),
            ][_currentIndex],
        bottomNavigationBar: SafeArea(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0F1E30).withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: const Color(0xFF4A9EFF).withValues(alpha: 0.08),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4A9EFF).withValues(alpha: 0.06),
                  blurRadius: 32,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BottomNavigationBar(
                currentIndex: _currentIndex,
                selectedItemColor: AppColors.accentBlue,
                unselectedItemColor: const Color(0xFF3D5A73),
                backgroundColor: Colors.transparent,
                type: BottomNavigationBarType.fixed,
                elevation: 0,
                showSelectedLabels: false,
                showUnselectedLabels: false,
                onTap: (index) => setState(() => _currentIndex = index),
                items: [
                  _buildNavItem(Icons.home_filled),
                  _buildNavItem(Icons.history),
                  _buildNavItem(Icons.bar_chart),
                  _buildNavItem(Icons.person_outline),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem(IconData icon) {
    return BottomNavigationBarItem(
      icon: Icon(icon),
      activeIcon: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.accentBlue),
          const SizedBox(height: 4),
          Container(
            width: 12,
            height: 2,
            decoration: BoxDecoration(
              color: AppColors.accentBlue,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
      label: '',
    );
  }

  Widget _buildDashboardContent(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, _) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Top Bar ─────────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: AppColors.accentBlue.withValues(
                              alpha: 0.10,
                            ),
                            child: const Icon(
                              Icons.person_outline,
                              color: AppColors.textPrimary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hello, Rifky',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.1,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Welcome back ✨',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.labelSmall?.copyWith(
                                    color: AppColors.textCaption,
                                    fontSize: 11,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.notifications_none,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // ── Balance Card ─────────────────────────────────────────────
                _buildBalanceCard(context, provider),
                const SizedBox(height: 32),

                // ── Quick Actions ────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: _buildQuickAction(
                        context: context,
                        icon: Icons.add,
                        label: 'Add Money',
                        onTap:
                            () => Navigator.pushNamed(
                              context,
                              '/add-transaction',
                              arguments: true,
                            ),
                      ),
                    ),
                    Expanded(
                      child: _buildQuickAction(
                        context: context,
                        icon: Icons.remove,
                        label: 'Withdraw',
                        onTap:
                            () => Navigator.pushNamed(
                              context,
                              '/add-transaction',
                              arguments: false,
                            ),
                      ),
                    ),
                    Expanded(
                      child: _buildQuickAction(
                        context: context,
                        icon: Icons.receipt_long_outlined,
                        label: 'Request',
                        onTap: () => Navigator.pushNamed(context, '/request'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 36),

                // ── Recent Transactions ──────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Transactions',
                      style: Theme.of(
                        context,
                      ).textTheme.titleMedium?.copyWith(letterSpacing: 0.2),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _currentIndex = 1),
                      child: Text(
                        'View All',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.accentBlue,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ── Transaction list or empty state ──────────────────────────
                if (provider.recentTransactions.isEmpty)
                  _buildEmptyTransactions(context)
                else
                  ...provider.recentTransactions.map(
                    (tx) => _buildTransactionCard(context, tx),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBalanceCard(BuildContext context, TransactionProvider provider) {
    final balance = provider.balance;
    final weekly = provider.weeklyChange;
    final isWeeklyPositive = weekly >= 0;
    final fmt = NumberFormat('#,###', 'id_ID');

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D1F3C), Color(0xFF091528)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: AppColors.accentBlue.withValues(alpha: 0.04),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total Balance',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 10),
            // ── Animated Balance Counter ──────────────────────────
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: balance),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder:
                  (_, value, __) => Text(
                    'Rp ${NumberFormat('#,###', 'id_ID').format(value.round())}',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      letterSpacing: -1.0,
                      shadows: [
                        Shadow(
                          color: AppColors.accentBlue.withValues(alpha: 0.22),
                          blurRadius: 24,
                        ),
                      ],
                    ),
                  ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  isWeeklyPositive ? Icons.arrow_upward : Icons.arrow_downward,
                  color:
                      isWeeklyPositive
                          ? AppColors.accentGreen
                          : AppColors.accentRed,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    weekly == 0
                        ? 'No change this week'
                        : 'Rp ${fmt.format(weekly.abs())} this week',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color:
                          isWeeklyPositive
                              ? AppColors.accentGreen
                              : AppColors.accentRed,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // ── Income vs Expense ratio bar ───────────────────────
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Income',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.textCaption,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '+ Rp ${fmt.format(provider.totalIncome)}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.accentGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 32,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Expense',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.textCaption,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '- Rp ${fmt.format(provider.totalExpense)}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.accentRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyTransactions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withValues(alpha: 0.06),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.accentBlue.withValues(alpha: 0.12),
                ),
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                size: 36,
                color: AppColors.accentBlue.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Your ledger is empty',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Start by adding your first income\nor expense above',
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

  Widget _buildQuickAction({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.accentBlue.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: AppColors.accentBlue.withValues(alpha: 0.08),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accentBlue.withValues(alpha: 0.20),
                  blurRadius: 16,
                  spreadRadius: 0,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: AppColors.accentBlue.withValues(alpha: 0.85),
              size: 20,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textCaption,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(BuildContext context, TransactionModel tx) {
    final isIncome = tx.type == 'income';
    final amountColor = isIncome ? AppColors.accentGreen : AppColors.accentRed;
    final sign = isIncome ? '+' : '-';

    final categoryIcons = {
      'Food & Dining': Icons.fastfood,
      'Transportation': Icons.directions_car,
      'Entertainment': Icons.movie,
      'Healthcare': Icons.local_hospital,
      'Household': Icons.home,
      'Education': Icons.school,
      'Others': Icons.category_outlined,
    };
    final categoryIcon = categoryIcons[tx.category] ?? Icons.category_outlined;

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
            child: Icon(categoryIcon, color: AppColors.textHeader, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.name,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(letterSpacing: 0.1),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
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
          Text(
            '$sign Rp ${NumberFormat('#,###', 'id_ID').format(tx.amount)}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: amountColor,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
