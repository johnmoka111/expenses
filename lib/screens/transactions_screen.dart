import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import '../utils/helpers.dart';
import 'add_expense_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _searchQuery = '';
  String _sortBy = 'date_desc';
  String? _filterCategoryId;
  DateTime _selectedMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Initialiser le provider au démarrage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ExpenseProvider>(context, listen: false).init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        // Récupérer les dépenses du mois
        List<ExpenseModel> expenses = provider.getExpensesByMonth(
          _selectedMonth.year,
          _selectedMonth.month,
        );

        // Filtrer par catégorie
        if (_filterCategoryId != null && _filterCategoryId!.isNotEmpty) {
          expenses = expenses
              .where((e) => e.categoryId == _filterCategoryId)
              .toList();
        }

        // Recherche textuelle
        if (_searchQuery.isNotEmpty) {
          final q = _searchQuery.toLowerCase();
          expenses = expenses.where((e) {
            final category = provider.getCategoryById(e.categoryId);
            return e.description.toLowerCase().contains(q) ||
                (category?.name.toLowerCase().contains(q) ?? false) ||
                e.paymentMethod.toLowerCase().contains(q);
          }).toList();
        }

        // Tri
        switch (_sortBy) {
          case 'date_asc':
            expenses.sort((a, b) => a.date.compareTo(b.date));
            break;
          case 'amount_desc':
            expenses.sort((a, b) => b.amount.compareTo(a.amount));
            break;
          case 'amount_asc':
            expenses.sort((a, b) => a.amount.compareTo(b.amount));
            break;
          case 'category':
            expenses.sort((a, b) {
              final catA = provider.getCategoryById(a.categoryId)?.name ?? '';
              final catB = provider.getCategoryById(b.categoryId)?.name ?? '';
              return catA.compareTo(catB);
            });
            break;
          default: // 'date_desc'
            expenses.sort((a, b) => b.date.compareTo(a.date));
        }

        final monthTotal = expenses.fold(0.0, (sum, e) => sum + e.amount);

        return Scaffold(
          backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
          body: SafeArea(
            child: Column(
              children: [
                // En-tête
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Transactions',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6C63FF).withValues(alpha: 0.15), // Remplacé kPrimaryColor
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          formatAmount(monthTotal, provider.currencySymbol),
                          style: const TextStyle(
                            color: Color(0xFF6C63FF), // Remplacé kPrimaryColor
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Sélecteur de mois
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left_rounded),
                        onPressed: () {
                          setState(() {
                            _selectedMonth = DateTime(
                              _selectedMonth.year,
                              _selectedMonth.month - 1,
                              1,
                            );
                          });
                        },
                      ),
                      GestureDetector(
                        onTap: _pickMonth,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF5F5F5), // Remplacé kCardDark/kCardLight
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            formatMonthYear(_selectedMonth),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right_rounded),
                        onPressed: () {
                          setState(() {
                            _selectedMonth = DateTime(
                              _selectedMonth.year,
                              _selectedMonth.month + 1,
                              1,
                            );
                          });
                        },
                      ),
                    ],
                  ),
                ),

                // Barre de recherche et filtres
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Rechercher...',
                            prefixIcon: const Icon(Icons.search, color: Color(0xFFB0B0B0)), // Remplacé kSubtextDark
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF5F5F5), // Remplacé kCardDark/kCardLight
                          ),
                          onChanged: (val) => setState(() => _searchQuery = val),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _FilterButton(
                        icon: Icons.sort_rounded,
                        onTap: _showSortOptions,
                      ),
                      const SizedBox(width: 4),
                      _FilterButton(
                        icon: Icons.filter_list_rounded,
                        isActive: _filterCategoryId != null,
                        onTap: () => _showCategoryFilter(provider),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Liste des transactions
                Expanded(
                  child: expenses.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 60,
                                color: isDark ? const Color(0xFFB0B0B0) : const Color(0xFF757575), // Remplacé kSubtextDark/kSubtextLight
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _searchQuery.isNotEmpty || _filterCategoryId != null
                                    ? 'Aucune transaction trouvée'
                                    : 'Aucune transaction ce mois-ci',
                                style: TextStyle(
                                  color: isDark ? const Color(0xFFB0B0B0) : const Color(0xFF757575), // Remplacé kSubtextDark/kSubtextLight
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (_searchQuery.isNotEmpty || _filterCategoryId != null)
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _searchQuery = '';
                                      _filterCategoryId = null;
                                    });
                                  },
                                  child: const Text('Effacer les filtres'),
                                ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                          itemCount: expenses.length,
                          itemBuilder: (context, index) {
                            final expense = expenses[index];
                            
                            // Trouver la catégorie correspondante
                            final category = provider.getCategoryById(expense.categoryId);

                            return Dismissible(
                              key: Key(expense.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.red.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                              ),
                              confirmDismiss: (direction) async {
                                return await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Confirmer la suppression'),
                                    content: const Text(
                                      'Voulez-vous vraiment supprimer cette transaction ?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx, false),
                                        child: const Text('Annuler'),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx, true),
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.red,
                                        ),
                                        child: const Text('Supprimer'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              onDismissed: (direction) {
                                provider.deleteExpense(expense.id);
                                showSnack(context, 'Transaction supprimée');
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF5F5F5), // Remplacé kCardDark/kCardLight
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AddExpenseScreen(expense: expense),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(16),
                                  child: Row(
                                    children: [
                                      // Icône de catégorie
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: (category?.color ?? Colors.grey).withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          category?.icon ?? Icons.help_outline,
                                          color: category?.color ?? Colors.grey,
                                          size: 22,
                                        ),
                                      ),
                                      
                                      const SizedBox(width: 14),
                                      
                                      // Détails de la transaction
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
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.calendar_today_outlined,
                                                  size: 10,
                                                  color: isDark ? const Color(0xFFB0B0B0) : const Color(0xFF757575), // Remplacé kSubtextDark/kSubtextLight
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  getRelativeDate(expense.date),
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: isDark ? const Color(0xFFB0B0B0) : const Color(0xFF757575), // Remplacé kSubtextDark/kSubtextLight
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      
                                      // Montant
                                      Text(
                                        '-${formatAmount(expense.amount, provider.currencySymbol)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Sélecteur de mois
  void _pickMonth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('fr', 'FR'),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) {
      setState(() {
        _selectedMonth = DateTime(picked.year, picked.month, 1);
      });
    }
  }

  // Options de tri
  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Trier par',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ..._getSortOptions().map((option) {
              final isSelected = _sortBy == option['key'];
              return ListTile(
                leading: Icon(
                  isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: isSelected ? const Color(0xFF6C63FF) : Colors.grey, // Remplacé kPrimaryColor
                ),
                title: Text(option['label']!),
                onTap: () {
                  setState(() {
                    _sortBy = option['key']!;
                  });
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  // Méthode pour obtenir les options de tri (remplace kSortOptions)
  List<Map<String, String>> _getSortOptions() {
    return const [
      {'key': 'date_desc', 'label': 'Plus récent'},
      {'key': 'date_asc', 'label': 'Plus ancien'},
      {'key': 'amount_desc', 'label': 'Montant (plus élevé)'},
      {'key': 'amount_asc', 'label': 'Montant (plus faible)'},
      {'key': 'category', 'label': 'Catégorie'},
    ];
  }

  // Filtre par catégorie
  void _showCategoryFilter(ExpenseProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Filtrer par catégorie',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (_filterCategoryId != null)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _filterCategoryId = null;
                      });
                      Navigator.pop(context);
                    },
                    child: const Text('Effacer'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: provider.categories.map((category) {
                final isSelected = _filterCategoryId == category.id;
                return FilterChip(
                  label: Text(category.name),
                  avatar: Icon(
                    category.icon,
                    size: 16,
                    color: category.color,
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _filterCategoryId = selected ? category.id : null;
                    });
                    Navigator.pop(context);
                  },
                  backgroundColor: isSelected ? category.color.withValues(alpha: 0.2) : null,
                  selectedColor: category.color.withValues(alpha: 0.3),
                  checkmarkColor: category.color,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget bouton de filtre
class _FilterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isActive;

  const _FilterButton({
    required this.icon,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFF6C63FF).withValues(alpha: 0.2) // Remplacé kPrimaryColor
              : (isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF5F5F5)), // Remplacé kCardDark/kCardLight
          borderRadius: BorderRadius.circular(12),
          border: isActive
              ? Border.all(color: const Color(0xFF6C63FF), width: 1.5) // Remplacé kPrimaryColor
              : null,
        ),
        child: Icon(
          icon,
          size: 20,
          color: isActive 
              ? const Color(0xFF6C63FF) // Remplacé kPrimaryColor
              : (isDark ? Colors.white70 : Colors.black54),
        ),
      ),
    );
  }
}