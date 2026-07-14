class Transaction {
  final String id;
  final String type; // 'income' or 'expense'
  final double amount;
  final String name;
  final String category;
  final String? note;
  final DateTime date;
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.name,
    required this.category,
    this.note,
    required this.date,
    required this.createdAt,
  });
}

class RequestItem {
  final String id;
  final String name;
  final double totalAmount;
  final double paidAmount;
  final String status; // 'unpaid' or 'paid'
  final DateTime createdAt;

  RequestItem({
    required this.id,
    required this.name,
    required this.totalAmount,
    required this.paidAmount,
    required this.status,
    required this.createdAt,
  });
}

class DummyData {
  static final List<Transaction> transactions = [
    Transaction(
      id: 't1',
      type: 'expense',
      amount: 45000,
      name: 'Lunch at Padang Restaurant',
      category: 'Food & Dining',
      date: DateTime.now().subtract(const Duration(hours: 2)),
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    Transaction(
      id: 't2',
      type: 'expense',
      amount: 150000,
      name: 'E-wallet Topup',
      category: 'Transportation',
      date: DateTime.now().subtract(const Duration(days: 1)),
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Transaction(
      id: 't3',
      type: 'income',
      amount: 1500000,
      name: 'Monthly Allowance',
      category: 'Others',
      date: DateTime.now().subtract(const Duration(days: 2)),
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Transaction(
      id: 't4',
      type: 'expense',
      amount: 120000,
      name: 'Movie Tickets',
      category: 'Entertainment',
      date: DateTime.now().subtract(const Duration(days: 3)),
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Transaction(
      id: 't5',
      type: 'expense',
      amount: 25000,
      name: 'Iced Coffee',
      category: 'Food & Dining',
      date: DateTime.now().subtract(const Duration(days: 4)),
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
    Transaction(
      id: 't6',
      type: 'income',
      amount: 300000,
      name: 'Freelance Project',
      category: 'Others',
      date: DateTime.now().subtract(const Duration(days: 5)),
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    Transaction(
      id: 't7',
      type: 'expense',
      amount: 60000,
      name: 'Pharmacy',
      category: 'Healthcare',
      date: DateTime.now().subtract(const Duration(days: 6)),
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
    ),
    Transaction(
      id: 't8',
      type: 'expense',
      amount: 800000,
      name: 'Monthly Rent',
      category: 'Household',
      date: DateTime.now().subtract(const Duration(days: 7)),
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
    ),
    Transaction(
      id: 't9',
      type: 'expense',
      amount: 30000,
      name: 'Parking & Gas',
      category: 'Transportation',
      date: DateTime.now().subtract(const Duration(days: 8)),
      createdAt: DateTime.now().subtract(const Duration(days: 8)),
    ),
    Transaction(
      id: 't10',
      type: 'expense',
      amount: 85000,
      name: 'Notebooks',
      category: 'Education',
      date: DateTime.now().subtract(const Duration(days: 10)),
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
  ];

  static final List<RequestItem> requests = [
    RequestItem(
      id: 'r1',
      name: 'Graduation Fee',
      totalAmount: 2000000,
      paidAmount: 0,
      status: 'unpaid',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    RequestItem(
      id: 'r2',
      name: 'Next Month Rent',
      totalAmount: 800000,
      paidAmount: 800000,
      status: 'paid',
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
  ];
}
