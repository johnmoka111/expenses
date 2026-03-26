import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import 'about_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Consumer<ExpenseProvider>(
        builder: (context, provider, _) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Paramètres',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              // ─── Apparence ──────────────────────────────────────────
              _SectionTitle(title: 'Apparence'),
              _SettingsTile(
                icon: Icons.dark_mode_rounded,
                iconColor: const Color(0xFF6C63FF),
                title: 'Mode sombre',
                subtitle: provider.isDarkMode ? 'Activé' : 'Désactivé',
                trailing: Switch(
                  value: provider.isDarkMode,
                  activeColor: kPrimaryColor,
                  onChanged: (val) => provider.toggleDarkMode(val),
                ),
              ),

              const SizedBox(height: 16),

              // ─── Devise ────────────────────────────────────────────
              _SectionTitle(title: 'Devise'),
              _SettingsTile(
                icon: Icons.attach_money_rounded,
                iconColor: const Color(0xFF43E97B),
                title: 'Devise',
                subtitle:
                    '${provider.currencySymbol} (${provider.currencyCode})',
                onTap: () => _showCurrencyPicker(context, provider),
              ),

              const SizedBox(height: 16),

              // ─── Budget ────────────────────────────────────────────
              _SectionTitle(title: 'Budget'),
              _SettingsTile(
                icon: Icons.account_balance_wallet_rounded,
                iconColor: const Color(0xFFFFB347),
                title: 'Budget mensuel',
                subtitle: provider.monthlyBudget > 0
                    ? formatAmount(
                        provider.monthlyBudget, provider.currencySymbol)
                    : 'Non défini',
                onTap: () => _showBudgetDialog(context, provider),
              ),

              const SizedBox(height: 16),

              // ─── Données ───────────────────────────────────────────
              _SectionTitle(title: 'Données'),
              _SettingsTile(
                icon: Icons.file_download_outlined,
                iconColor: const Color(0xFF29B6F6),
                title: 'Exporter en CSV',
                subtitle: 'Télécharger vos données',
                onTap: () {
                  provider.exportAndShareCsv().catchError((e) {
                    showSnack(context, 'Erreur lors de l\'export: $e');
                  });
                },
              ),
              _SettingsTile(
                icon: Icons.delete_forever_rounded,
                iconColor: kAccentColor,
                title: 'Effacer toutes les données',
                subtitle: 'Supprimer toutes les dépenses',
                onTap: () => _confirmClearData(context, provider),
              ),

              const SizedBox(height: 16),

              // ─── Notifications ─────────────────────────────────────
              _SectionTitle(title: 'Notifications'),
              _SettingsTile(
                icon: Icons.notifications_rounded,
                iconColor: const Color(0xFFAB47BC),
                title: 'Rappels',
                subtitle: 'Rappel quotidien d\'enregistrement',
                trailing: Switch(
                  value: false,
                  activeColor: kPrimaryColor,
                  onChanged: (_) {
                    showSnack(context, 'Les notifications seront bientôt disponibles');
                  },
                ),
              ),

              const SizedBox(height: 16),

              // ─── Sauvegarde ─────────────────────────────────────────
              _SectionTitle(title: 'Sauvegarde'),
              _SettingsTile(
                icon: Icons.cloud_upload_rounded,
                iconColor: const Color(0xFF38F9D7),
                title: 'Sauvegarde Cloud',
                subtitle: 'Bientôt disponible',
                onTap: () {
                  showSnack(context, 'La sauvegarde cloud sera disponible prochainement');
                },
              ),

              const SizedBox(height: 16),

              // ─── À propos ──────────────────────────────────────────
              _SectionTitle(title: 'À propos'),
              _SettingsTile(
                icon: Icons.person_rounded,
                iconColor: kPrimaryColor,
                title: 'À propos du développeur',
                subtitle: '$kDeveloperName - $kDeveloperUniversity',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AboutScreen()),
                ),
              ),
              _SettingsTile(
                icon: Icons.info_rounded,
                iconColor: const Color(0xFF78909C),
                title: 'Version',
                subtitle: kAppVersion,
              ),

              const SizedBox(height: 80),
            ],
          );
        },
      ),
    );
  }

  void _showCurrencyPicker(
      BuildContext context, ExpenseProvider provider) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choisir la devise',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...kCurrencies.map(
              (c) => ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      c['symbol']!,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
                title: Text(c['name']!),
                subtitle: Text(c['code']!),
                trailing: provider.currencyCode == c['code']
                    ? const Icon(Icons.check_circle,
                        color: kPrimaryColor)
                    : null,
                onTap: () {
                  provider.setCurrency(c['code']!, c['symbol']!);
                  Navigator.pop(context);
                  showSnack(context, 'Devise: ${c['name']} (${c['symbol']})');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBudgetDialog(
      BuildContext context, ExpenseProvider provider) {
    final ctrl = TextEditingController(
      text: provider.monthlyBudget > 0
          ? provider.monthlyBudget.toStringAsFixed(0)
          : '',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Budget mensuel'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Montant',
            suffixText: provider.currencySymbol,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              final budget = double.tryParse(ctrl.text) ?? 0;
              provider.setMonthlyBudget(budget);
              Navigator.pop(ctx);
              showSnack(
                  context,
                  budget > 0
                      ? 'Budget défini: ${formatAmount(budget, provider.currencySymbol)}'
                      : 'Budget supprimé');
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _confirmClearData(
      BuildContext context, ExpenseProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Attention'),
        content: const Text(
            'Êtes-vous sûr de vouloir supprimer TOUTES vos données ?\nCette action est irréversible !'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              provider.clearAllData();
              Navigator.pop(ctx);
              showSnack(context, 'Données effacées');
            },
            child: const Text('Supprimer tout',
                style: TextStyle(color: kAccentColor)),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
          color: isDark ? kSubtextDark : kSubtextLight,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isDark ? kCardDark : kCardLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.w500, fontSize: 14)),
        subtitle: Text(subtitle,
            style: TextStyle(
                fontSize: 12,
                color: isDark ? kSubtextDark : kSubtextLight)),
        trailing: trailing ??
            (onTap != null
                ? Icon(Icons.chevron_right,
                    color: isDark ? kSubtextDark : kSubtextLight)
                : null),
        onTap: onTap,
      ),
    );
  }
}
