import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/budget_entry.dart';
import '../state/app_scope.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  void _changeMonth(int amount) {
    setState(() => _month = DateTime(_month.year, _month.month + amount));
  }

  Future<void> _addEntry() => showDialog<void>(
        context: context,
        builder: (_) => const AddBudgetEntryDialog(),
      );

  String _money(double amount) => 'LKR ${amount.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final entries = state.budgetEntriesForMonth(_month);
    final income = entries
        .where((entry) => entry.isIncome)
        .fold<double>(0, (sum, entry) => sum + entry.amount);
    final expenses = entries
        .where((entry) => !entry.isIncome)
        .fold<double>(0, (sum, entry) => sum + entry.amount);
    final balance = income - expenses;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Previous month',
              onPressed: () => _changeMonth(-1),
              icon: Icon(Icons.chevron_left, color: context.textColor),
            ),
            Text(
              '${_monthNames[_month.month - 1]} ${_month.year}',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: context.textColor,
              ),
            ),
            IconButton(
              tooltip: 'Next month',
              onPressed: () => _changeMonth(1),
              icon: Icon(Icons.chevron_right, color: context.textColor),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: _addEntry,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add entry'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                label: 'Income',
                value: _money(income),
                icon: Icons.south_west,
                color: Colors.green.shade700,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                label: 'Expenses',
                value: _money(expenses),
                icon: Icons.north_east,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                label: 'Balance',
                value: _money(balance),
                icon: Icons.account_balance_wallet_outlined,
                color: balance < 0 ? Colors.redAccent : context.textColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Transactions',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: context.textColor,
          ),
        ),
        const SizedBox(height: 10),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text(
                'No entries for this month yet.',
                style: TextStyle(color: context.mutedColor),
              ),
            ),
          )
        else
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _BudgetEntryTile(
                entry: entry,
                amountText: _money(entry.amount),
                onDelete: () => state.deleteBudgetEntry(entry.id),
              ),
            ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardSurface(context.panelColor),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.26)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(color: context.mutedColor)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: context.textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetEntryTile extends StatelessWidget {
  const _BudgetEntryTile({
    required this.entry,
    required this.amountText,
    required this.onDelete,
  });

  final BudgetEntry entry;
  final String amountText;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final color = entry.isIncome ? Colors.green.shade700 : AppColors.accent;
    final date =
        '${entry.date.day.toString().padLeft(2, '0')}/${entry.date.month.toString().padLeft(2, '0')}/${entry.date.year}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardSurface(context.panelColor),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: color.withValues(alpha: 0.14),
            child: Icon(
              entry.isIncome ? Icons.add : Icons.remove,
              size: 18,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: context.textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${entry.category} · $date',
                  style: TextStyle(fontSize: 11, color: context.mutedColor),
                ),
              ],
            ),
          ),
          Text(
            '${entry.isIncome ? '+' : '−'} $amountText',
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
          IconButton(
            tooltip: 'Delete entry',
            onPressed: onDelete,
            icon: Icon(Icons.delete_outline, color: context.mutedColor),
          ),
        ],
      ),
    );
  }
}

class AddBudgetEntryDialog extends StatefulWidget {
  const AddBudgetEntryDialog({super.key});

  @override
  State<AddBudgetEntryDialog> createState() => _AddBudgetEntryDialogState();
}

class _AddBudgetEntryDialogState extends State<AddBudgetEntryDialog> {
  static const _expenseCategories = [
    'Food',
    'Transport',
    'Bills',
    'Shopping',
    'Health',
    'Other',
  ];
  static const _incomeCategories = ['Salary', 'Freelance', 'Business', 'Other'];

  final _title = TextEditingController();
  final _amount = TextEditingController();
  bool _isIncome = false;
  String _category = _expenseCategories.first;
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
    );
    if (date != null) setState(() => _date = date);
  }

  void _save() {
    final amount = double.tryParse(_amount.text.trim().replaceAll(',', ''));
    if (_title.text.trim().isEmpty || amount == null || amount <= 0) return;
    AppScope.read(context).addBudgetEntry(
      title: _title.text,
      category: _category,
      amount: amount,
      date: _date,
      isIncome: _isIncome,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categories = _isIncome ? _incomeCategories : _expenseCategories;
    return AlertDialog(
      title: const Text('Add budget entry'),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: false,
                    label: Text('Expense'),
                    icon: Icon(Icons.north_east),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text('Income'),
                    icon: Icon(Icons.south_west),
                  ),
                ],
                selected: {_isIncome},
                onSelectionChanged: (selection) => setState(() {
                  _isIncome = selection.first;
                  _category = _isIncome ? _incomeCategories.first : 'Food';
                }),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _title,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount (LKR)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final category in categories)
                    DropdownMenuItem(value: category, child: Text(category)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today_outlined, size: 17),
                  label: Text(
                    '${_date.day.toString().padLeft(2, '0')}/${_date.month.toString().padLeft(2, '0')}/${_date.year}',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save entry')),
      ],
    );
  }
}
