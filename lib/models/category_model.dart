import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class CategoryModel {
  String id;
  String name;
  int iconCodePoint;
  int colorValue;
  double budget;
  bool isDefault;

  CategoryModel({
    String? id,
    required this.name,
    required this.iconCodePoint,
    required this.colorValue,
    this.budget = 0.0,
    this.isDefault = false,
  }) : id = id ?? const Uuid().v4();

  Color get color => Color(colorValue);
  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');

  CategoryModel copyWith({
    String? name,
    int? iconCodePoint,
    int? colorValue,
    double? budget,
  }) {
    return CategoryModel(
      id: id,
      name: name ?? this.name,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      colorValue: colorValue ?? this.colorValue,
      budget: budget ?? this.budget,
      isDefault: isDefault,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'iconCodePoint': iconCodePoint,
        'colorValue': colorValue,
        'budget': budget,
        'isDefault': isDefault,
      };

  factory CategoryModel.fromMap(Map<String, dynamic> map) => CategoryModel(
        id: map['id'],
        name: map['name'],
        iconCodePoint: map['iconCodePoint'],
        colorValue: map['colorValue'],
        budget: (map['budget'] as num).toDouble(),
        isDefault: map['isDefault'] ?? false,
      );
}
