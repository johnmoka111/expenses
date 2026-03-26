import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/category_icon.dart';

class AddExpenseScreen extends StatefulWidget {
  final ExpenseModel? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();
  String _paymentMethod = 'cash';

  bool get _isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final e = widget.expense!;
      _amountController.text = e.amount.toStringAsFixed(0);
      _descriptionController.text = e.description;
      _selectedCategoryId = e.categoryId;
      _selectedDate = e.date;
      _paymentMethod = e.paymentMethod;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<ExpenseProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier la dépense' : 'Ajouter une dépense'),
        actions: _isEditing
            ? [
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Color(0xFFFF6584)), // Remplacé kAccentColor
                  onPressed: _confirmDelete,
                ),
              ]
            : null,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ─── Amount ─────────────────────────────────────────────
            const Text(
              'Montant',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient( // Remplacé kPrimaryGradient
                  colors: [Color(0xFF6C63FF), Color(0xFF9A62FF), Color(0xFF43E97B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: '0',
                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 36),
                  suffixText: provider.currencySymbol,
                  suffixStyle: const TextStyle(color: Colors.white70, fontSize: 18),
                  border: InputBorder.none,
                  fillColor: Colors.transparent,
                  filled: false,
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Entrez un montant';
                  final n = double.tryParse(val);
                  if (n == null || n <= 0) return 'Montant invalide';
                  return null;
                },
              ),
            ),

            const SizedBox(height: 24),

            // ─── Category ───────────────────────────────────────────
            const Text(
              'Catégorie',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            const SizedBox(height: 12),
            CategorySelectorGrid(
              categories: provider.categories,
              selectedId: _selectedCategoryId,
              onSelected: (id) => setState(() => _selectedCategoryId = id),
            ),

            if (_selectedCategoryId == null) ...[
              const SizedBox(height: 4),
              const Text(
                'Veuillez sélectionner une catégorie',
                style: TextStyle(color: Color(0xFFFF6584), fontSize: 12), // Remplacé kAccentColor
              ),
            ],

            const SizedBox(height: 24),

            // ─── Date ───────────────────────────────────────────────
            const Text(
              'Date',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF5F5F5), // Remplacé kCardDark/kCardLight
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        color: Color(0xFF6C63FF), size: 20), // Remplacé kPrimaryColor
                    const SizedBox(width: 12),
                    Text(
                      formatDateLong(_selectedDate),
                      style: const TextStyle(fontSize: 14),
                    ),
                    const Spacer(),
                    Icon(Icons.edit_rounded,
                        size: 16,
                        color: isDark ? const Color(0xFFB0B0B0) : const Color(0xFF757575)), // Remplacé kSubtextDark/kSubtextLight
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ─── Description ────────────────────────────────────────
            const Text(
              'Description',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Ex: Déjeuner au restaurant...',
              ),
            ),

            const SizedBox(height: 24),

            // ─── Payment Method ─────────────────────────────────────
            const Text(
              'Mode de paiement',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildPaymentChip('cash', 'Espèces', Icons.money_rounded, isDark),
                _buildPaymentChip('card', 'Carte', Icons.credit_card_rounded, isDark),
                _buildPaymentChip('mobile', 'Mobile Money', Icons.phone_android_rounded, isDark),
                _buildPaymentChip('transfer', 'Virement', Icons.swap_horiz_rounded, isDark),
              ], // Remplacé kPaymentMethods
            ),

            const SizedBox(height: 40),

            // ─── Buttons ────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(
                        color: isDark ? const Color(0xFFB0B0B0) : const Color(0xFF757575), // Remplacé kSubtextDark/kSubtextLight
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Annuler'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(_isEditing ? 'Modifier' : 'Sauvegarder'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // Nouvelle méthode pour construire les chips de paiement
  Widget _buildPaymentChip(String key, String label, IconData icon, bool isDark) {
    final isActive = _paymentMethod == key;
    return ChoiceChip(
      label: Text(label),
      avatar: Icon(icon, size: 18),
      selected: isActive,
      selectedColor: const Color(0xFF6C63FF).withOpacity(0.25), // Remplacé kPrimaryColor
      onSelected: (_) => setState(() => _paymentMethod = key),
    );
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      showSnack(context, 'Sélectionnez une catégorie', isError: true);
      return;
    }

    final provider = context.read<ExpenseProvider>();
    final amount = double.parse(_amountController.text);

    if (_isEditing) {
      provider.updateExpense(widget.expense!.copyWith(
        amount: amount,
        categoryId: _selectedCategoryId,
        date: _selectedDate,
        description: _descriptionController.text.trim(),
        paymentMethod: _paymentMethod,
      ));
      showSnack(context, 'Dépense modifiée');
    } else {
      provider.addExpense(ExpenseModel(
        amount: amount,
        categoryId: _selectedCategoryId!,
        date: _selectedDate,
        description: _descriptionController.text.trim(),
        paymentMethod: _paymentMethod,
      ));
      showSnack(context, 'Dépense ajoutée');
    }

    Navigator.pop(context);
  }

  void _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer'),
        content: const Text('Supprimer définitivement cette dépense ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer', style: TextStyle(color: Color(0xFFFF6584))), // Remplacé kAccentColor
          ),
        ],
      ),
    );
    if (confirmed == true) {
      context.read<ExpenseProvider>().deleteExpense(widget.expense!.id);
      showSnack(context, 'Dépense supprimée');
      Navigator.pop(context);
    }
  }
}