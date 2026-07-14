import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/transaction_model.dart';
import '../../data/providers/transaction_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  bool _isIncome = true;
  final _amountController = TextEditingController();
  final _nameController = TextEditingController();
  final _noteController = TextEditingController();
  String? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;
  String _amountRaw = ''; // digits only, driven by custom numpad
  String? _selectedMood;  // one of: '😊' '😐' '😔' '😤' '🤩' | null

  void _numpadTap(String key) {
    setState(() {
      if (key == '⌫') {
        if (_amountRaw.isNotEmpty) {
          _amountRaw = _amountRaw.substring(0, _amountRaw.length - 1);
        }
      } else if (key == '000') {
        _amountRaw += '000';
      } else {
        if (_amountRaw.length < 12) _amountRaw += key;
      }
      _amountController.text = _amountRaw;
    });
  }

  static const _categories = [
    'Food & Dining',
    'Transportation',
    'Education',
    'Entertainment',
    'Healthcare',
    'Household',
    'Others',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is bool) _isIncome = args;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.accentBlue,
            surface: AppColors.bgCard,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _save() async {
    final amountText = _amountController.text.trim();
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      _showSnack('Please enter a valid amount');
      return;
    }
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showSnack('Please enter a transaction name');
      return;
    }

    setState(() => _isSaving = true);

    final tx = TransactionModel(
      id: const Uuid().v4(),
      type: _isIncome ? 'income' : 'expense',
      amount: amount,
      name: name,
      category: _selectedCategory ?? 'Others',
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      date: _selectedDate,
      createdAt: DateTime.now(),
      mood: _selectedMood,
    );

    await context.read<TransactionProvider>().addTransaction(tx);

    if (mounted) {
      setState(() => _isSaving = false);
      Navigator.pop(context);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  InputDecoration _fieldDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
      prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
      filled: true,
      fillColor: AppColors.bgBase,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accentBlue),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = _isIncome ? AppColors.accentGreen : AppColors.accentRed;
    final title = _isIncome ? 'Add Money' : 'Withdraw';

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(title, style: Theme.of(context).textTheme.headlineMedium),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // ── Amount Display ────────────────────────────────────────
              Center(
                child: Text(
                  _amountRaw.isEmpty ? 'Rp 0' : 'Rp ${NumberFormat('#,###', 'id_ID').format(int.parse(_amountRaw))}',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: color,
                    letterSpacing: -1.0,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Type Toggle ───────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isIncome = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: !_isIncome ? AppColors.accentRed : AppColors.bgCard,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            bottomLeft: Radius.circular(12),
                          ),
                          border: Border.all(
                            color: !_isIncome ? AppColors.accentRed : AppColors.border,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Expense',
                          style: TextStyle(
                            color: !_isIncome ? Colors.white : AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isIncome = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _isIncome ? AppColors.accentGreen : AppColors.bgCard,
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(12),
                            bottomRight: Radius.circular(12),
                          ),
                          border: Border.all(
                            color: _isIncome ? AppColors.accentGreen : AppColors.border,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Income',
                          style: TextStyle(
                            color: _isIncome ? Colors.white : AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Custom Numpad ──────────────────────────────────────
              _buildNumpad(color),
              const SizedBox(height: 24),

              // ── Form ──────────────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _nameController,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                      decoration: _fieldDecoration('Transaction Name', Icons.title),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: _fieldDecoration('Category', Icons.category_outlined),
                      dropdownColor: AppColors.bgCard,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                      items: _categories
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (val) => setState(() => _selectedCategory = val),
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: _pickDate,
                      child: AbsorbPointer(
                        child: TextField(
                          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                          decoration: _fieldDecoration(
                            DateFormat('dd MMM yyyy').format(_selectedDate),
                            Icons.calendar_today_outlined,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _noteController,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                      decoration: _fieldDecoration('Notes (Optional)', Icons.note_alt_outlined),
                    ),
                    const SizedBox(height: 20),
                    _buildMoodSelector(),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // ── Save Button ───────────────────────────────────────────────
              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildMoodSelector() {
    const moods = ['😊', '😐', '😔', '😤', '🤩'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How are you feeling?',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textCaption,
                fontSize: 11,
                letterSpacing: 0.3,
              ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: moods.map((emoji) {
            final isSelected = _selectedMood == emoji;
            return GestureDetector(
              onTap: () => setState(
                () => _selectedMood = isSelected ? null : emoji,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF4A9EFF).withValues(alpha: 0.18)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF4A9EFF).withValues(alpha: 0.55)
                        : AppColors.border.withValues(alpha: 0.40),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Center(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 180),
                    style: TextStyle(fontSize: isSelected ? 24 : 20),
                    child: Text(emoji),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildNumpad(Color accentColor) {
    final keys = [
      '1', '2', '3',
      '4', '5', '6',
      '7', '8', '9',
      '000', '0', '⌫',
    ];
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.2,
      children: keys.map((key) {
        final isDelete = key == '⌫';
        return GestureDetector(
          onTap: () => _numpadTap(key),
          child: Container(
            decoration: BoxDecoration(
              color: isDelete
                  ? accentColor.withValues(alpha: 0.10)
                  : AppColors.bgCard.withValues(alpha: 0.80),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDelete
                    ? accentColor.withValues(alpha: 0.20)
                    : AppColors.border,
              ),
            ),
            alignment: Alignment.center,
            child: isDelete
                ? Icon(Icons.backspace_outlined, color: accentColor, size: 20)
                : Text(
                    key,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.5,
                        ),
                  ),
          ),
        );
      }).toList(),
    );
  }
}
