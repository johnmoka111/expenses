import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category_model.dart';
import '../providers/expense_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Catégories')),
      body: Consumer<ExpenseProvider>(
        builder: (context, provider, _) {
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: provider.categories.length,
            itemBuilder: (_, i) {
              final cat = provider.categories[i];
              final total = provider.getTotalByCategory(cat.id, null, null);

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: isDark ? kCardDark : kCardLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 6),
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: cat.color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(cat.icon, color: cat.color, size: 22),
                  ),
                  title: Text(
                    cat.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total: ${formatAmount(total, provider.currencySymbol)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? kSubtextDark : kSubtextLight,
                        ),
                      ),
                      if (cat.budget > 0)
                        Text(
                          'Budget: ${formatAmount(cat.budget, provider.currencySymbol)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? kSubtextDark : kSubtextLight,
                          ),
                        ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: () =>
                            _showEditDialog(context, provider, cat),
                      ),
                      if (!cat.isDefault)
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              size: 20, color: kAccentColor),
                          onPressed: () =>
                              _confirmDelete(context, provider, cat),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    _showCategoryForm(context, null);
  }

  void _showEditDialog(
      BuildContext context, ExpenseProvider provider, CategoryModel cat) {
    _showCategoryForm(context, cat);
  }

  void _showCategoryForm(BuildContext context, CategoryModel? existing) {
    final nameCtrl =
        TextEditingController(text: existing?.name ?? '');
    final budgetCtrl = TextEditingController(
        text: existing?.budget.toStringAsFixed(0) ?? '0');
    int selectedColor = existing?.colorValue ?? 0xFF6C63FF;
    int selectedIcon =
        existing?.iconCodePoint ?? Icons.category.codePoint;

    final availableColors = [
      0xFFFF6584, 0xFF43E97B, 0xFF6C63FF, 0xFFFF8A65,
      0xFFFFB347, 0xFF38F9D7, 0xFFAB47BC, 0xFF29B6F6,
      0xFF66BB6A, 0xFF78909C, 0xFFE91E63, 0xFFFF5722,
      0xFF009688, 0xFF3F51B5, 0xFF795548,
    ];

    final availableIcons = [
      Icons.restaurant, Icons.directions_car, Icons.home,
      Icons.medical_services, Icons.movie, Icons.school,
      Icons.shopping_bag, Icons.bolt, Icons.savings,
      Icons.sports_esports, Icons.flight, Icons.pets,
      Icons.phone_android, Icons.laptop, Icons.fitness_center,
      Icons.music_note, Icons.local_cafe, Icons.brush,
      Icons.build, Icons.more_horiz,
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
                20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    existing != null
                        ? 'Modifier la catégorie'
                        : 'Nouvelle catégorie',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nom de la catégorie',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: budgetCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Budget (optionnel)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Couleur',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: availableColors.map((c) {
                      final isActive = selectedColor == c;
                      return GestureDetector(
                        onTap: () =>
                            setModalState(() => selectedColor = c),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Color(c),
                            borderRadius: BorderRadius.circular(8),
                            border: isActive
                                ? Border.all(
                                    color: Colors.white, width: 3)
                                : null,
                          ),
                          child: isActive
                              ? const Icon(Icons.check,
                                  color: Colors.white, size: 18)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text('Icône',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: availableIcons.map((icon) {
                      final isActive =
                          selectedIcon == icon.codePoint;
                      return GestureDetector(
                        onTap: () => setModalState(
                            () => selectedIcon = icon.codePoint),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isActive
                                ? Color(selectedColor)
                                    .withOpacity(0.2)
                                : Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: isActive
                                ? Border.all(
                                    color: Color(selectedColor),
                                    width: 2)
                                : null,
                          ),
                          child: Icon(icon,
                              size: 22,
                              color: isActive
                                  ? Color(selectedColor)
                                  : null),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        final name = nameCtrl.text.trim();
                        if (name.isEmpty) return;
                        final budget =
                            double.tryParse(budgetCtrl.text) ?? 0.0;
                        final provider = context
                            .read<ExpenseProvider>();

                        if (existing != null) {
                          provider.updateCategory(
                            existing.copyWith(
                              name: name,
                              iconCodePoint: selectedIcon,
                              colorValue: selectedColor,
                              budget: budget,
                            ),
                          );
                          showSnack(context, 'Catégorie modifiée');
                        } else {
                          provider.addCategory(CategoryModel(
                            name: name,
                            iconCodePoint: selectedIcon,
                            colorValue: selectedColor,
                            budget: budget,
                          ));
                          showSnack(context, 'Catégorie ajoutée');
                        }
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                          existing != null ? 'Modifier' : 'Ajouter'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, ExpenseProvider provider, CategoryModel cat) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer'),
        content: Text(
            'Supprimer la catégorie "${cat.name}" et toutes ses dépenses ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteCategory(cat.id);
              Navigator.pop(ctx);
              showSnack(context, 'Catégorie supprimée');
            },
            child: const Text('Supprimer',
                style: TextStyle(color: kAccentColor)),
          ),
        ],
      ),
    );
  }
}
