// lib/database_helper.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static const String _inventoryKey = 'inventory_items';

  // CREATE: Add a new inventory item
  Future<int> insertItem(Map<String, dynamic> item) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> items = prefs.getStringList(_inventoryKey) ?? [];

    item['id'] = DateTime.now().millisecondsSinceEpoch;
    items.add(json.encode(item));

    await prefs.setStringList(_inventoryKey, items);
    return 1;
  }

  // READ: Get all inventory items
  Future<List<Map<String, dynamic>>> getAllItems() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> items = prefs.getStringList(_inventoryKey) ?? [];

    return items.map((itemJson) {
      final item = json.decode(itemJson) as Map<String, dynamic>;
      return item;
    }).toList();
  }

  // DELETE: Delete an item by ID
  Future<int> deleteItem(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> items = prefs.getStringList(_inventoryKey) ?? [];

    items.removeWhere((itemJson) {
      final item = json.decode(itemJson) as Map<String, dynamic>;
      return item['id'] == id;
    });

    await prefs.setStringList(_inventoryKey, items);
    return 1;
  }
}
