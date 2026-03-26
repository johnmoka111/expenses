import 'package:uuid/uuid.dart';

class ExpenseModel {
  String id;
  double amount;
  String categoryId;
  DateTime date;
  String description;
  String paymentMethod;
  DateTime createdAt;
  String? notes;
  bool isRecurring;
  String? recurringId;

  ExpenseModel({
    String? id,
    required this.amount,
    required this.categoryId,
    required this.date,
    this.description = '',
    this.paymentMethod = 'Espèces',
    DateTime? createdAt,
    this.notes,
    this.isRecurring = false,
    this.recurringId,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  // Getter pour obtenir le montant formaté (utile pour l'affichage)
  String get formattedAmount => '${amount.toStringAsFixed(2)} €';
  
  // Getter pour vérifier si la dépense est du mois en cours
  bool get isCurrentMonth {
    final now = DateTime.now();
    return date.month == now.month && date.year == now.year;
  }

  // Getter pour obtenir une date formatée
  String get formattedDate => '${date.day}/${date.month}/${date.year}';

  // Getter pour savoir si c'est une dépense récurrente
  bool get hasRecurringId => recurringId != null && recurringId!.isNotEmpty;

  // Méthode pour copier avec modifications
  ExpenseModel copyWith({
    double? amount,
    String? categoryId,
    DateTime? date,
    String? description,
    String? paymentMethod,
    String? notes,
    bool? isRecurring,
    String? recurringId,
  }) {
    return ExpenseModel(
      id: id,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      description: description ?? this.description,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt,
      notes: notes ?? this.notes,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringId: recurringId ?? this.recurringId,
    );
  }

  // Convertir en Map pour stockage (SharedPreferences, Hive, etc.)
  Map<String, dynamic> toMap() => {
        'id': id,
        'amount': amount,
        'categoryId': categoryId,
        'date': date.toIso8601String(),
        'description': description,
        'paymentMethod': paymentMethod,
        'createdAt': createdAt.toIso8601String(),
        'notes': notes,
        'isRecurring': isRecurring,
        'recurringId': recurringId,
      };

  // Créer une instance depuis un Map
  factory ExpenseModel.fromMap(Map<String, dynamic> map) => ExpenseModel(
        id: map['id'],
        amount: (map['amount'] as num).toDouble(),
        categoryId: map['categoryId'],
        date: DateTime.parse(map['date']),
        description: map['description'] ?? '',
        paymentMethod: map['paymentMethod'] ?? 'Espèces',
        createdAt: map['createdAt'] != null 
            ? DateTime.parse(map['createdAt']) 
            : null,
        notes: map['notes'],
        isRecurring: map['isRecurring'] ?? false,
        recurringId: map['recurringId'],
      );

  // Pour les dépenses récurrentes, créer une nouvelle instance avec la date du mois suivant
  ExpenseModel createNextRecurring() {
    if (!isRecurring) return this;
    
    return ExpenseModel(
      amount: amount,
      categoryId: categoryId,
      date: DateTime(date.year, date.month + 1, date.day),
      description: description,
      paymentMethod: paymentMethod,
      notes: notes,
      isRecurring: true,
      recurringId: recurringId,
    );
  }

  @override
  String toString() {
    return 'ExpenseModel(id: $id, amount: $amount, categoryId: $categoryId, date: $date, description: $description)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExpenseModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}