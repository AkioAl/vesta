import 'package:flutter/foundation.dart';
import '../models/transaction_model.dart';
import '../models/request_model.dart';
import '../services/hive_service.dart';

class TransactionProvider extends ChangeNotifier {
  List<TransactionModel> _transactions = [];
  List<RequestModel> _requests = [];

  // ── Getters ───────────────────────────────────────────────────────────────

  List<TransactionModel> get transactions => _transactions;
  List<RequestModel> get requests => _requests;

  List<TransactionModel> get recentTransactions =>
      _transactions.take(3).toList();

  double get balance {
    double b = 0;
    for (final tx in _transactions) {
      b += tx.type == 'income' ? tx.amount : -tx.amount;
    }
    return b;
  }

  double get totalIncome => _transactions
      .where((tx) => tx.type == 'income')
      .fold(0.0, (sum, tx) => sum + tx.amount);

  double get totalExpense => _transactions
      .where((tx) => tx.type == 'expense')
      .fold(0.0, (sum, tx) => sum + tx.amount);

  /// Net change over the last 7 days (positive = gained, negative = spent more)
  double get weeklyChange {
    final since = DateTime.now().subtract(const Duration(days: 7));
    double net = 0;
    for (final tx in _transactions) {
      if (tx.date.isAfter(since)) {
        net += tx.type == 'income' ? tx.amount : -tx.amount;
      }
    }
    return net;
  }

  // ── Filtered helpers ──────────────────────────────────────────────────────

  List<TransactionModel> transactionsByPeriod(String period) {
    final now = DateTime.now();
    if (period == 'Daily') {
      return _transactions.where((tx) {
        final localDate = tx.date.toLocal();
        return localDate.year == now.year &&
               localDate.month == now.month &&
               localDate.day == now.day;
      }).toList();
    }
    
    DateTime since;
    if (period == 'Weekly') {
      since = now.subtract(const Duration(days: 7));
    } else { // Monthly
      since = now.subtract(const Duration(days: 30));
    }
    return _transactions.where((tx) => tx.date.isAfter(since)).toList();
  }

  double totalExpenseByPeriod(String period) => transactionsByPeriod(period)
      .where((tx) => tx.type == 'expense')
      .fold(0.0, (sum, tx) => sum + tx.amount);

  /// Category totals for expense transactions in a given period
  Map<String, double> categoryBreakdown(String period) {
    final map = <String, double>{};
    for (final tx in transactionsByPeriod(period)) {
      if (tx.type == 'expense') {
        map[tx.category] = (map[tx.category] ?? 0) + tx.amount;
      }
    }
    // Sort descending by amount
    final sorted = Map.fromEntries(
      map.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
    return sorted;
  }

  /// Returns mood → average expense amount, for moods with ≥1 tagged expense.
  /// Only includes transactions that have a mood set.
  /// Sorted descending by average spend.
  Map<String, double> getMoodPattern() {
    final totals = <String, double>{};
    final counts = <String, int>{};
    for (final tx in _transactions) {
      if (tx.mood != null && tx.type == 'expense') {
        totals[tx.mood!] = (totals[tx.mood!] ?? 0) + tx.amount;
        counts[tx.mood!] = (counts[tx.mood!] ?? 0) + 1;
      }
    }
    final avg = <String, double>{};
    for (final mood in totals.keys) {
      avg[mood] = totals[mood]! / counts[mood]!;
    }
    final sorted = Map.fromEntries(
      avg.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
    return sorted;
  }

  /// Total number of expense transactions with mood data
  int get moodTaggedCount =>
      _transactions.where((tx) => tx.mood != null && tx.type == 'expense').length;

  // ── Load ──────────────────────────────────────────────────────────────────

  void loadAll() {
    _transactions = HiveService.getAllTransactions();
    _requests = HiveService.getAllRequests();
    notifyListeners();
  }

  // ── Transactions CRUD ─────────────────────────────────────────────────────

  Future<void> addTransaction(TransactionModel tx) async {
    await HiveService.addTransaction(tx);
    _transactions = HiveService.getAllTransactions();
    notifyListeners();
  }

  Future<void> deleteTransaction(String id) async {
    await HiveService.deleteTransaction(id);
    _transactions = HiveService.getAllTransactions();
    notifyListeners();
  }

  // ── Requests CRUD ─────────────────────────────────────────────────────────

  Future<void> addRequest(RequestModel req) async {
    await HiveService.addRequest(req);
    _requests = HiveService.getAllRequests();
    notifyListeners();
  }

  Future<void> markRequestAsPaid(String id) async {
    await HiveService.markRequestAsPaid(id);
    _requests = HiveService.getAllRequests();
    notifyListeners();
  }

  Future<void> deleteRequest(String id) async {
    await HiveService.deleteRequest(id);
    _requests = HiveService.getAllRequests();
    notifyListeners();
  }
}
