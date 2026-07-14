import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';
import '../models/request_model.dart';

class HiveService {
  static Box<TransactionModel>? _txBoxInstance;
  static Box<RequestModel>? _reqBoxInstance;

  static Box<TransactionModel> get _txBox => _txBoxInstance!;
  static Box<RequestModel> get _reqBox => _reqBoxInstance!;

  static Future<void> initForUser(String userId) async {
    _txBoxInstance = await Hive.openBox<TransactionModel>('transactions_$userId');
    _reqBoxInstance = await Hive.openBox<RequestModel>('requests_$userId');
  }

  static Future<void> closeForUser() async {
    await _txBoxInstance?.close();
    await _reqBoxInstance?.close();
    _txBoxInstance = null;
    _reqBoxInstance = null;
  }

  // ── Transactions ──────────────────────────────────────────────────────────

  static Future<void> addTransaction(TransactionModel tx) async {
    await _txBox.put(tx.id, tx);
  }

  static List<TransactionModel> getAllTransactions() {
    final list = _txBox.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  static Future<void> deleteTransaction(String id) async {
    await _txBox.delete(id);
  }

  // ── Requests ──────────────────────────────────────────────────────────────

  static Future<void> addRequest(RequestModel req) async {
    await _reqBox.put(req.id, req);
  }

  static List<RequestModel> getAllRequests() {
    final list = _reqBox.values.toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  static Future<void> markRequestAsPaid(String id) async {
    final req = _reqBox.get(id);
    if (req != null) {
      req.status = 'paid';
      req.paidAmount = req.totalAmount;
      await req.save();
    }
  }

  static Future<void> deleteRequest(String id) async {
    await _reqBox.delete(id);
  }

  // ── Computed ──────────────────────────────────────────────────────────────

  static double getBalance() {
    double balance = 0;
    for (final tx in _txBox.values) {
      balance += tx.type == 'income' ? tx.amount : -tx.amount;
    }
    return balance;
  }
}
