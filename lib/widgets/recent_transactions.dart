import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../screens/add_expense_screen.dart';

class RecentTransactions extends StatelessWidget {
  final int limit;

  const RecentTransactions({super.key, this.limit = 5});

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final expenses = provider.expenses.take(limit).toList();
        if (expenses.isEmpty) {
          return _buildEmpty(context);
        }
        return Column(
          children: expenses.map((e) => _TransactionTile(expense: e)).toList(),
        );
      },
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.receipt_long, size: 50, color: isDark ? kSubtextDark : kSubtextLight),
          const SizedBox(height: 12),
          Text(
            'Aucune transaction',
            style: TextStyle(
              color: isDark ? kSubtextDark : kSubtextLight,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ajoutez votre première dépense !',
            style: TextStyle(
              color: isDark ? kSubtextDark : kSubtextLight,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final ExpenseModel expense;

  const _TransactionTile({required this.expense});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<ExpenseProvider>();
    final category = provider.getCategoryById(expense.categoryId);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dismissible(
      key: Key(expense.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: kAccentColor.withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: kAccentColor),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Supprimer'),
            content: const Text('Voulez-vous supprimer cette dépense ?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Annuler'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Supprimer', style: TextStyle(color: kAccentColor)),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) {
        provider.deleteExpense(expense.id);
        showSnack(context, 'Dépense supprimée');
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? kCardDark : kCardLight,
          borderRadius: BorderRadius.circular(16),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddExpenseScreen(expense: expense),
              ),
            );
          },
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: (category?.color ?? Colors.grey).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  category?.icon ?? Icons.help_outline,
                  color: category?.color ?? Colors.grey,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.description.isNotEmpty
                          ? expense.description
                          : (category?.name ?? 'Dépense'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      getRelativeDate(expense.date),
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? kSubtextDark : kSubtextLight,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '-${formatAmount(expense.amount, provider.currencySymbol)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: kAccentColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
