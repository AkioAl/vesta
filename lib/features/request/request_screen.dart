import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/request_model.dart';
import '../../data/providers/transaction_provider.dart';
import '../../shared/widgets/main_background.dart';
import '../../shared/widgets/premium_card.dart';

class RequestScreen extends StatefulWidget {
  const RequestScreen({super.key});

  @override
  State<RequestScreen> createState() => _RequestScreenState();
}

class _RequestScreenState extends State<RequestScreen> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _addRequest() async {
    final name = _nameController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());

    if (name.isEmpty) {
      _showSnack('Please enter a need name');
      return;
    }
    if (amount == null || amount <= 0) {
      _showSnack('Please enter a valid amount');
      return;
    }

    setState(() => _isSaving = true);

    final req = RequestModel(
      id: const Uuid().v4(),
      name: name,
      totalAmount: amount,
      paidAmount: 0,
      status: 'unpaid',
      createdAt: DateTime.now(),
    );

    await context.read<TransactionProvider>().addRequest(req);

    if (mounted) {
      setState(() => _isSaving = false);
      _nameController.clear();
      _amountController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request added')),
      );
    }
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  InputDecoration _fieldDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
      prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
      filled: true,
      fillColor: AppColors.bgBase,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
    return MainBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Requests',
            style: Theme.of(context).textTheme.headlineMedium),
        centerTitle: true,
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, _) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Add Form ───────────────────────────────────────────────
                  PremiumCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        TextField(
                          controller: _nameController,
                          style: const TextStyle(
                              color: AppColors.textPrimary, fontSize: 14),
                          decoration: _fieldDecoration(
                              'Need Name (e.g. Graduation)', Icons.edit_note),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          style: const TextStyle(
                              color: AppColors.textPrimary, fontSize: 14),
                          decoration: _fieldDecoration(
                              'Total Amount (Rp)', Icons.attach_money),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _isSaving ? null : _addRequest,
                          child: _isSaving
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Add Request'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),

                  // ── Active Requests ────────────────────────────────────────
                  Text(
                    'Active Requests',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(letterSpacing: 0.2),
                  ),
                  const SizedBox(height: 16),

                  if (provider.requests.isEmpty)
                    _buildEmptyState(context)
                  else
                    ...provider.requests
                        .map((r) => _buildRequestCard(context, r, provider)),
                ],
              ),
            ),
          );
        },
      ),
    ),  // Scaffold
  );   // MainBackground
}

  Widget _buildEmptyState(BuildContext context) {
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
                Icons.receipt_outlined,
                size: 36,
                color: AppColors.accentBlue.withValues(alpha: 0.50),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No active requests',
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 6),
            Text(
              'Track payments you need to make\nby adding a request above',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: AppColors.textCaption),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard(
      BuildContext context, RequestModel request, TransactionProvider provider) {
    final bool isPaid = request.status == 'paid';
    final double progress =
        request.totalAmount > 0 ? request.paidAmount / request.totalAmount : 0;
    final fmt = NumberFormat('#,###', 'id_ID');

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgCard.withValues(alpha: 0.50),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorderSubtle),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlueGlow,
            blurRadius: 16,
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.bgCard.withValues(alpha: 0.80),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.receipt_long,
                          color: AppColors.accentBlue, size: 18),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            request.name,
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.1),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Rp ${fmt.format(request.totalAmount)}',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isPaid
                      ? AppColors.accentGreen.withValues(alpha: 0.12)
                      : AppColors.accentRed.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: isPaid
                          ? AppColors.accentGreen.withValues(alpha: 0.4)
                          : AppColors.accentRed.withValues(alpha: 0.4)),
                ),
                child: Text(
                  isPaid ? 'Paid' : 'Unpaid',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isPaid
                            ? AppColors.accentGreen
                            : AppColors.accentRed,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.bgBase,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.accentBlue),
              minHeight: 6,
            ),
          ),
          if (!isPaid) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => provider.markRequestAsPaid(request.id),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  backgroundColor:
                      AppColors.accentBlue.withValues(alpha: 0.08),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Mark as Paid',
                    style: TextStyle(
                        color: AppColors.accentBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
