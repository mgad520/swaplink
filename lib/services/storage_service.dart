import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/item_model.dart';

class StorageService {
  static const String _itemsKey = 'items';
  static const String _userNameKey = 'userName';
  static const String _userPhoneKey = 'userPhone';
  static const String _userCampusKey = 'userCampus';
  static const String _userEmailKey = 'userEmail';

  // Save all items
  Future<void> saveItems(List<Item> items) async {
    final prefs = await SharedPreferences.getInstance();
    final itemsJson = items.map((item) => item.toMap()).toList();
    await prefs.setString(_itemsKey, jsonEncode(itemsJson));
  }

  // Get all items
  Future<List<Item>> getItems() async {
    final prefs = await SharedPreferences.getInstance();
    final itemsString = prefs.getString(_itemsKey);

    if (itemsString == null || itemsString.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> itemsJson = jsonDecode(itemsString);
      return itemsJson.map((json) => Item.fromMap(json)).toList();
    } catch (e) {
      print('Error loading items: $e');
      return [];
    }
  }

  // Add a new item
  Future<void> addItem(Item item) async {
    final items = await getItems();
    items.insert(0, item); // Add to beginning for newest first
    await saveItems(items);
  }

  // Delete an item
  Future<void> deleteItem(String itemId) async {
    final items = await getItems();
    items.removeWhere((item) => item.id == itemId);
    await saveItems(items);
  }

  // Get items by campus
  Future<List<Item>> getItemsByCampus(String campus) async {
    final items = await getItems();
    return items.where((item) => item.ownerCampus == campus).toList();
  }

  // Get current user info
  Future<Map<String, String?>> getUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString(_userNameKey),
      'phone': prefs.getString(_userPhoneKey),
      'campus': prefs.getString(_userCampusKey),
      'email': prefs.getString(_userEmailKey),
    };
  }

  // Save user info
  Future<void> saveUserInfo({
    required String name,
    required String phone,
    required String campus,
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, name);
    await prefs.setString(_userPhoneKey, phone);
    await prefs.setString(_userCampusKey, campus);
    await prefs.setString(_userEmailKey, email);
    await prefs.setBool('isLoggedIn', true);
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  // Clear all data (logout)
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
  // Add this method to the StorageService class

  // Update item status
  Future<void> updateItemStatus(String itemId, String newStatus) async {
    final items = await getItems();
    final index = items.indexWhere((item) => item.id == itemId);

    if (index != -1) {
      items[index] = items[index].copyWith(status: newStatus);
      await saveItems(items);
    }
  }
}
