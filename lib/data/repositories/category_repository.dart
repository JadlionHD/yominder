import 'package:flutter/material.dart';
import '../../domain/models/category.dart';
import '../services/database_service.dart';

class CategoryRepository {
  final DatabaseService _databaseService = DatabaseService.instance;

  Future<int> create(Category category) async {
    final db = await _databaseService.database;
    return await db.insert('categories', category.toMap());
  }

  Future<List<Category>> getAll() async {
    final db = await _databaseService.database;
    final maps = await db.query('categories', orderBy: 'is_default DESC, name ASC');
    return maps.map((map) => Category.fromMap(map)).toList();
  }

  Future<int> delete(int id) async {
    final db = await _databaseService.database;
    return await db.delete(
      'categories',
      where: 'id = ? AND is_default = ?',
      whereArgs: [id, 0],
    );
  }

  Future<bool> isInUse(int id) async {
    final db = await _databaseService.database;
    final result = await db.query(
      'reminders',
      where: 'category_id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<void> seedDefaults() async {
    final categories = await getAll();
    if (categories.isNotEmpty) return;

    final defaults = [
      Category(name: 'Work', color: Colors.blue, isDefault: true),
      Category(name: 'Personal', color: Colors.green, isDefault: true),
      Category(name: 'Health', color: Colors.red, isDefault: true),
      Category(name: 'Shopping', color: Colors.orange, isDefault: true),
      Category(name: 'Other', color: Colors.grey, isDefault: true),
    ];

    for (final category in defaults) {
      await create(category);
    }
  }
}
