import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class Category extends Equatable {
  final int? id;
  final String name;
  final Color color;
  final bool isDefault;

  const Category({
    this.id,
    required this.name,
    required this.color,
    this.isDefault = false,
  });

  Category copyWith({
    int? id,
    String? name,
    Color? color,
    bool? isDefault,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'color': color.toARGB32(),
      'is_default': isDefault ? 1 : 0,
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as int?,
      name: map['name'] as String,
      color: Color(map['color'] as int),
      isDefault: map['is_default'] == 1,
    );
  }

  @override
  List<Object?> get props => [id, name, color, isDefault];
}
