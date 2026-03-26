import 'package:uuid/uuid.dart';
import 'package:flutter/material.dart';

class SavingsGoalModel {
  String id;
  String title;
  double targetAmount;
  double savedAmount;
  DateTime deadline;
  int iconCodePoint;
  int colorValue;

  SavingsGoalModel({
    String? id,
    required this.title,
    required this.targetAmount,
    this.savedAmount = 0.0,
    required this.deadline,
    this.iconCodePoint = 0xe581, // Icons.savings_rounded
    this.colorValue = 0xFF6C63FF,
  }) : id = id ?? const Uuid().v4();

  double get progress =>
      targetAmount == 0 ? 0 : (savedAmount / targetAmount).clamp(0, 1);
  double get remaining => (targetAmount - savedAmount).clamp(0, double.infinity);
  bool get isCompleted => savedAmount >= targetAmount;

  SavingsGoalModel copyWith({
    String? title,
    double? targetAmount,
    double? savedAmount,
    DateTime? deadline,
    int? iconCodePoint,
    int? colorValue,
  }) {
    return SavingsGoalModel(
      id: id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      deadline: deadline ?? this.deadline,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'targetAmount': targetAmount,
        'savedAmount': savedAmount,
        'deadline': deadline.toIso8601String(),
        'iconCodePoint': iconCodePoint,
        'colorValue': colorValue,
      };

  factory SavingsGoalModel.fromMap(Map<String, dynamic> map) => SavingsGoalModel(
        id: map['id'],
        title: map['title'],
        targetAmount: (map['targetAmount'] as num).toDouble(),
        savedAmount: (map['savedAmount'] as num).toDouble(),
        deadline: DateTime.parse(map['deadline']),
        iconCodePoint: map['iconCodePoint'] ?? (map['iconEmoji'] != null ? 0xe581 : 0xe581),
        colorValue: map['colorValue'] ?? 0xFF6C63FF,
      );
}
