import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/savings_goal_model.dart';
import '../providers/expense_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class SavingsScreen extends StatelessWidget {
  const SavingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Objectifs d\'épargne')),
      body: Consumer<ExpenseProvider>(
        builder: (context, provider, _) {
          final goals = provider.savingsGoals;

          if (goals.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.savings_rounded,
                      size: 80, color: kPrimaryColor.withValues(alpha: 0.4)),
                  const SizedBox(height: 20),
                  const Text(
                    'Aucun objectif d\'épargne',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Définissez vos objectifs d\'épargne\npour mieux gérer votre budget !',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isDark ? kSubtextDark : kSubtextLight,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _showGoalForm(context, null),
                    icon: const Icon(Icons.add),
                    label: const Text('Créer un objectif'),
                  ),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Summary card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: kGreenGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF43E97B).withValues(alpha: 0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.stars_rounded,
                        color: Colors.white, size: 40),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Vos objectifs',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${goals.where((g) => g.isCompleted).length}/${goals.length} atteints',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? kCardDark : kCardLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.lightbulb_outline,
                            color: Color(0xFFFFB347), size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Suggestions d\'économie',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const _SuggestionRow(
                      text: 'Réduisez les dépenses loisirs de 10%',
                      icon: Icons.movie_outlined,
                    ),
                    const _SuggestionRow(
                      text: 'Préparez vos repas à la maison',
                      icon: Icons.restaurant_outlined,
                    ),
                    const _SuggestionRow(
                      text: 'Utilisez le transport en commun',
                      icon: Icons.directions_bus_outlined,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Mes objectifs',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),

              ...goals.map(
                (goal) => _GoalCard(goal: goal),
              ),
              const SizedBox(height: 80),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showGoalForm(context, null),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  void _showGoalForm(BuildContext context, SavingsGoalModel? existing) {
    final titleCtrl =
        TextEditingController(text: existing?.title ?? '');
    final targetCtrl = TextEditingController(
        text: existing?.targetAmount.toStringAsFixed(0) ?? '');
    final savedCtrl = TextEditingController(
        text: existing?.savedAmount.toStringAsFixed(0) ?? '0');
    DateTime deadline =
        existing?.deadline ?? DateTime.now().add(const Duration(days: 90));
    int iconCode = existing?.iconCodePoint ?? Icons.stars_rounded.codePoint;
    int colorVal = existing?.colorValue ?? 0xFF6C63FF;

    final availableIcons = [
      Icons.stars_rounded,
      Icons.home_rounded,
      Icons.directions_car_rounded,
      Icons.flight_takeoff_rounded,
      Icons.smartphone_rounded,
      Icons.laptop_rounded,
      Icons.school_rounded,
      Icons.savings_rounded,
      Icons.card_giftcard_rounded,
      Icons.beach_access_rounded,
    ];
    final colors = [
      0xFF6C63FF, 0xFF43E97B, 0xFFFF6584, 0xFFFFB347,
      0xFF29B6F6, 0xFFAB47BC, 0xFFFF8A65, 0xFF38F9D7,
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existing != null
                      ? 'Modifier l\'objectif'
                      : 'Nouvel objectif',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Titre de l\'objectif'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: targetCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Montant cible'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: savedCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Montant épargné'),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: deadline,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) {
                      setModalState(() => deadline = picked);
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date limite',
                      suffixIcon: Icon(Icons.calendar_today, size: 18),
                    ),
                    child: Text(formatDate(deadline)),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Icône',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: availableIcons
                      .map((icon) => GestureDetector(
                            onTap: () =>
                                setModalState(() => iconCode = icon.codePoint),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: iconCode == icon.codePoint
                                    ? Color(colorVal).withValues(alpha: 0.1)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: iconCode == icon.codePoint
                                      ? Color(colorVal)
                                      : Colors.grey.withValues(alpha: 0.2),
                                ),
                              ),
                              child: Icon(icon,
                                  color: iconCode == icon.codePoint
                                      ? Color(colorVal)
                                      : Colors.grey),
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),
                const Text('Couleur',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: colors
                      .map((c) => GestureDetector(
                            onTap: () =>
                                setModalState(() => colorVal = c),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: Color(c),
                                shape: BoxShape.circle,
                                border: colorVal == c
                                    ? Border.all(color: Colors.white, width: 3)
                                    : null,
                              ),
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final title = titleCtrl.text.trim();
                      final target = double.tryParse(targetCtrl.text) ?? 0;
                      final saved = double.tryParse(savedCtrl.text) ?? 0;

                      if (title.isEmpty || target <= 0) return;

                      final provider = context.read<ExpenseProvider>();
                      final goal = SavingsGoalModel(
                        id: existing?.id,
                        title: title,
                        targetAmount: target,
                        savedAmount: saved,
                        deadline: deadline,
                        iconCodePoint: iconCode,
                        colorValue: colorVal,
                      );

                      if (existing != null) {
                        provider.updateSavingsGoal(goal);
                      } else {
                        provider.addSavingsGoal(goal);
                      }
                      Navigator.pop(ctx);
                    },
                    child: Text(existing != null ? 'Modifier' : 'Créer'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final SavingsGoalModel goal;
  const _GoalCard({required this.goal});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context, listen: false);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? kCardDark : kCardLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Color(goal.colorValue).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  IconData(goal.iconCodePoint, fontFamily: 'MaterialIcons'),
                  color: Color(goal.colorValue),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    Text(
                      'Cible: ${formatAmount(goal.targetAmount, provider.currencySymbol)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? kSubtextDark : kSubtextLight,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: kAccentColor, size: 20),
                onPressed: () => provider.deleteSavingsGoal(goal.id),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progression: ${(goal.progress * 100).toInt()}%',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              Text(
                'Reste: ${formatAmount(goal.remaining, provider.currencySymbol)}',
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? kSubtextDark : kSubtextLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: goal.progress,
              minHeight: 8,
              backgroundColor: Color(goal.colorValue).withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation(Color(goal.colorValue)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  final String text;
  final IconData icon;
  const _SuggestionRow({required this.text, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 14, color: kPrimaryColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
