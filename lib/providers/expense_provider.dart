import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/expense_model.dart';
import '../models/category_model.dart';
import '../models/savings_goal_model.dart';
import '../utils/constants.dart';

class ExpenseProvider extends ChangeNotifier {
  List<ExpenseModel> _expenses = [];
  List<CategoryModel> _categories = [];
  List<SavingsGoalModel> _savingsGoals = [];

  // Settings
  String _currencySymbol = 'FC';
  String _currencyCode = 'CDF';
  bool _isDarkMode = true;
  double _monthlyBudget = 0.0;
  String _language = 'fr';

  // ─── Getters ─────────────────────────────────────────────────────────────
  List<ExpenseModel> get expenses => List.unmodifiable(_expenses);
  List<CategoryModel> get categories => List.unmodifiable(_categories);
  List<SavingsGoalModel> get savingsGoals => List.unmodifiable(_savingsGoals);
  String get currencySymbol => _currencySymbol;
  String get currencyCode => _currencyCode;
  bool get isDarkMode => _isDarkMode;
  double get monthlyBudget => _monthlyBudget;
  String get language => _language;

  // ─── Init ─────────────────────────────────────────────────────────────────
  Future<void> init() async {
    await _loadFromPrefs();
    if (_categories.isEmpty) _initDefaultCategories();
    notifyListeners();
  }

  void _initDefaultCategories() {
    _categories = kDefaultCategories.map((c) {
      return CategoryModel(
        id: c['id'],
        name: c['name'],
        iconCodePoint: (c['icon'] as IconData).codePoint,
        colorValue: c['color'],
        budget: c['budget'],
        isDefault: true,
      );
    }).toList();
    _saveToPrefs();
  }

  // ─── Expense CRUD ────────────────────────────────────────────────────────
  void addExpense(ExpenseModel expense) {
    _expenses.insert(0, expense);
    _saveToPrefs();
    notifyListeners();
  }

  void updateExpense(ExpenseModel updated) {
    final idx = _expenses.indexWhere((e) => e.id == updated.id);
    if (idx != -1) {
      _expenses[idx] = updated;
      _saveToPrefs();
      notifyListeners();
    }
  }

  void deleteExpense(String id) {
    _expenses.removeWhere((e) => e.id == id);
    _saveToPrefs();
    notifyListeners();
  }

  // ─── Category CRUD ────────────────────────────────────────────────────────
  void addCategory(CategoryModel category) {
    _categories.add(category);
    _saveToPrefs();
    notifyListeners();
  }

  void updateCategory(CategoryModel updated) {
    final idx = _categories.indexWhere((c) => c.id == updated.id);
    if (idx != -1) {
      _categories[idx] = updated;
      _saveToPrefs();
      notifyListeners();
    }
  }

  void deleteCategory(String id) {
    _categories.removeWhere((c) => c.id == id);
    _expenses.removeWhere((e) => e.categoryId == id);
    _saveToPrefs();
    notifyListeners();
  }

  // ─── Savings Goals CRUD ──────────────────────────────────────────────────
  void addSavingsGoal(SavingsGoalModel goal) {
    _savingsGoals.add(goal);
    _saveToPrefs();
    notifyListeners();
  }

  void updateSavingsGoal(SavingsGoalModel updated) {
    final idx = _savingsGoals.indexWhere((g) => g.id == updated.id);
    if (idx != -1) {
      _savingsGoals[idx] = updated;
      _saveToPrefs();
      notifyListeners();
    }
  }

  void deleteSavingsGoal(String id) {
    _savingsGoals.removeWhere((g) => g.id == id);
    _saveToPrefs();
    notifyListeners();
  }

  // ─── Queries ─────────────────────────────────────────────────────────────
  List<ExpenseModel> getExpensesByMonth(int year, int month) {
    return _expenses.where((e) {
      return e.date.year == year && e.date.month == month;
    }).toList();
  }

  List<ExpenseModel> getExpensesByCategory(String categoryId) {
    return _expenses.where((e) => e.categoryId == categoryId).toList();
  }

  List<ExpenseModel> searchExpenses(String query) {
    final q = query.toLowerCase();
    return _expenses.where((e) {
      final cat = getCategoryById(e.categoryId);
      return e.description.toLowerCase().contains(q) ||
          (cat?.name.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  double getTotalByMonth(int year, int month) {
    return getExpensesByMonth(year, month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double getTotalByCategory(String categoryId, int? year, int? month) {
    var list = getExpensesByCategory(categoryId);
    if (year != null && month != null) {
      list = list.where((e) => e.date.year == year && e.date.month == month).toList();
    }
    return list.fold(0.0, (sum, e) => sum + e.amount);
  }

  Map<String, double> getCategoryTotals(int year, int month) {
    final map = <String, double>{};
    for (final e in getExpensesByMonth(year, month)) {
      map[e.categoryId] = (map[e.categoryId] ?? 0) + e.amount;
    }
    return map;
  }

  double get totalExpenses =>
      _expenses.fold(0.0, (sum, e) => sum + e.amount);

  double get currentMonthTotal {
    final now = DateTime.now();
    return getTotalByMonth(now.year, now.month);
  }

  double get remainingBudget => _monthlyBudget - currentMonthTotal;

  CategoryModel? getCategoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  // ─── Settings ─────────────────────────────────────────────────────────────
  void setCurrency(String code, String symbol) {
    _currencyCode = code;
    _currencySymbol = symbol;
    _saveToPrefs();
    notifyListeners();
  }

  void toggleDarkMode(bool value) {
    _isDarkMode = value;
    _saveToPrefs();
    notifyListeners();
  }

  void setMonthlyBudget(double budget) {
    _monthlyBudget = budget;
    _saveToPrefs();
    notifyListeners();
  }

  void setLanguage(String lang) {
    _language = lang;
    _saveToPrefs();
    notifyListeners();
  }

  void clearAllData() {
    _expenses.clear();
    _savingsGoals.clear();
    _saveToPrefs();
    notifyListeners();
  }

  // ─── Persistence ─────────────────────────────────────────────────────────
  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(
        'expenses', jsonEncode(_expenses.map((e) => e.toMap()).toList()));
    prefs.setString(
        'categories', jsonEncode(_categories.map((c) => c.toMap()).toList()));
    prefs.setString(
        'goals', jsonEncode(_savingsGoals.map((g) => g.toMap()).toList()));
    prefs.setString('currencySymbol', _currencySymbol);
    prefs.setString('currencyCode', _currencyCode);
    prefs.setBool('isDarkMode', _isDarkMode);
    prefs.setDouble('monthlyBudget', _monthlyBudget);
    prefs.setString('language', _language);
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();

    final expensesJson = prefs.getString('expenses');
    if (expensesJson != null) {
      final List<dynamic> list = jsonDecode(expensesJson);
      _expenses = list.map((m) => ExpenseModel.fromMap(m)).toList();
      _expenses.sort((a, b) => b.date.compareTo(a.date));
    }

    final categoriesJson = prefs.getString('categories');
    if (categoriesJson != null) {
      final List<dynamic> list = jsonDecode(categoriesJson);
      _categories = list.map((m) => CategoryModel.fromMap(m)).toList();
    }

    final goalsJson = prefs.getString('goals');
    if (goalsJson != null) {
      final List<dynamic> list = jsonDecode(goalsJson);
      _savingsGoals = list.map((m) => SavingsGoalModel.fromMap(m)).toList();
    }

    _currencySymbol = prefs.getString('currencySymbol') ?? 'FC';
    _currencyCode = prefs.getString('currencyCode') ?? 'CDF';
    _isDarkMode = prefs.getBool('isDarkMode') ?? true;
    _monthlyBudget = prefs.getDouble('monthlyBudget') ?? 0.0;
    _language = prefs.getString('language') ?? 'fr';
  }

  // ─── CSV Export (save to file + share) ───────────────────────────────────
  String _buildCsvString() {
    final sb = StringBuffer();
    sb.writeln('Date,Montant,$currencyCode,Catégorie,Description,Mode de paiement');
    for (final e in _expenses) {
      final cat = getCategoryById(e.categoryId)?.name ?? 'Inconnu';
      final desc = e.description.replaceAll('"', '""');
      final date = '${e.date.day.toString().padLeft(2, '0')}/${e.date.month.toString().padLeft(2, '0')}/${e.date.year}';
      sb.writeln('$date,${e.amount},$_currencySymbol,"$cat","$desc",${e.paymentMethod}');
    }
    return sb.toString();
  }

  /// Returns the CSV string for simple preview
  String exportToCsvString() => _buildCsvString();

  /// Saves CSV to temp file and opens share dialog
  Future<void> exportAndShareCsv() async {
    final csvContent = _buildCsvString();
    final now = DateTime.now();
    final fileName =
        'depenses_${now.year}_${now.month.toString().padLeft(2, '0')}_${now.day.toString().padLeft(2, '0')}.csv';

    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsString(csvContent, encoding: utf8);

      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'text/csv')],
        subject: 'Mes dépenses - ExpenseTracker',
        text: 'Export de ${_expenses.length} transactions',
      );
    } catch (e) {
      debugPrint('CSV export error: $e');
      rethrow;
    }
  }
}
