import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/country/tax_regime.dart';
import '../../../generated/app_localizations.dart';
import '../../../data/models/expense_model.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../domain/providers/expense_provider.dart';
import '../../../core/utils/tax_label_helper.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  final ExpenseModel? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _amountController;
  late final TextEditingController _gstController;
  late final TextEditingController _vendorController;
  late final TextEditingController _gstinController;

  DateTime _date = DateTime.now();
  String _category = 'General';
  bool _isGstExpense = false;

  final List<String> _categories = [
    'Rent',
    'Salary',
    'Utilities',
    'Transport',
    'Marketing',
    'Office Supplies',
    'Raw Materials',
    'General',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.expense;
    _titleController = TextEditingController(text: e?.title);
    _descController = TextEditingController(text: e?.description);
    _amountController = TextEditingController(text: e?.amount.toString());
    _gstController = TextEditingController(
      text: e?.gstAmount?.toString() ?? '',
    );
    _vendorController = TextEditingController(text: e?.vendorName ?? '');
    _gstinController = TextEditingController(text: e?.gstin ?? '');
    if (e != null) {
      _date = e.date;
      _category = e.category;
      _isGstExpense = e.isGstExpense;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _amountController.dispose();
    _gstController.dispose();
    _vendorController.dispose();
    _gstinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.expense != null;
    final l10n = AppLocalizations.of(context)!;
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final isVat = (company?.taxRegime ?? countryConfig.defaultTaxRegime) ==
        TaxRegime.vat;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.editExpense : l10n.addExpense),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: l10n.expenseTitle,
                prefixIcon: const Icon(Icons.title_rounded),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? l10n.fieldRequired : null,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descController,
              decoration: InputDecoration(
                labelText: l10n.descriptionOptional,
                prefixIcon: const Icon(Icons.description_rounded),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: InputDecoration(
                labelText: l10n.category,
                prefixIcon: const Icon(Icons.category_rounded),
              ),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v ?? 'General'),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () => _pickDate(context),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.date,
                          style: Theme.of(context).textTheme.labelSmall!
                              .copyWith(
                                color: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.color,
                              ),
                        ),
                        Text(
                          '${_date.day}/${_date.month}/${_date.year}',
                          style: Theme.of(context).textTheme.bodyMedium!
                              .copyWith(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: InputDecoration(
                labelText: l10n.amount,
                prefixIcon: const Icon(Icons.attach_money_rounded),
                prefixText: '${countryConfig.currencySymbol} ',
              ),
              keyboardType: TextInputType.number,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? l10n.fieldRequired : null,
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.gstApplicable.replaceFirst('GST', TaxLabels.regimeTax(l10n, isVat: isVat))),
              value: _isGstExpense,
              onChanged: (v) => setState(() => _isGstExpense = v),
            ),
            if (_isGstExpense) ...[
              const SizedBox(height: 8),
              TextFormField(
                controller: _gstController,
                decoration: InputDecoration(
                  labelText: l10n.gstAmount.replaceFirst('GST', TaxLabels.regimeTax(l10n, isVat: isVat)),
                  prefixIcon: const Icon(Icons.percent_rounded),
                  prefixText: '${countryConfig.currencySymbol} ',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _gstinController,
                decoration: InputDecoration(
                  labelText: isVat
                      ? '${countryConfig.taxRegistrationLabel} (Optional)'
                      : l10n.vendorGstinOptional,
                  prefixIcon: const Icon(Icons.numbers),
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _vendorController,
              decoration: InputDecoration(
                labelText: l10n.vendorNameOptional,
                prefixIcon: const Icon(Icons.business_rounded),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(isEditing ? l10n.update : l10n.save),
              ),
            ),
            if (isEditing) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _delete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  child: Text(l10n.deleteExpense),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    final gst = _isGstExpense
        ? double.tryParse(_gstController.text.trim())
        : null;

    final expense = ExpenseModel(
      id:
          widget.expense?.id ??
          const Uuid().v4(),
      title: _titleController.text.trim(),
      description: _descController.text.trim().isEmpty
          ? null
          : _descController.text.trim(),
      amount: amount,
      date: _date,
      category: _category,
      isGstExpense: _isGstExpense,
      gstAmount: gst,
      gstin: _gstinController.text.trim().isEmpty
          ? null
          : _gstinController.text.trim(),
      vendorName: _vendorController.text.trim().isEmpty
          ? null
          : _vendorController.text.trim(),
      createdAt: widget.expense?.createdAt ?? DateTime.now(),
    );

    try {
      if (widget.expense != null) {
        await ref.read(expenseProvider.notifier).updateExpense(expense);
      } else {
        await ref.read(expenseProvider.notifier).addExpense(expense);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _delete() {
    if (widget.expense != null) {
      ref.read(expenseProvider.notifier).deleteExpense(widget.expense!.id);
      Navigator.pop(context);
    }
  }
}
