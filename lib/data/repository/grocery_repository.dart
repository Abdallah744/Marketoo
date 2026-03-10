import 'package:flutter/foundation.dart';

import '../db/database_helper.dart';
import '../models/category_model.dart';
import '../models/grocery_item_model.dart';
import '../models/grocery_list_model.dart';

class GroceryRepository extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  List<GroceryList> _activeLists = [];
  List<GroceryList> _historyLists = [];
  List<CategoryModel> _categories = [];

  List<GroceryList> get activeLists => _activeLists;
  List<GroceryList> get historyLists => _historyLists;
  List<CategoryModel> get categories => _categories;

  Future<void> loadCategories() async {
    _categories = await _dbHelper.getCategories();
    notifyListeners();
  }

  Future<void> loadLists() async {
    _activeLists = await _dbHelper.getLists(archived: false);
    _historyLists = await _dbHelper.getLists(archived: true);
    notifyListeners();
  }

  Future<void> addList(String title) async {
    final newList = GroceryList(
      title: title,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _dbHelper.insertList(newList);
    await loadLists();
  }

  Future<void> updateList(GroceryList list) async {
    await _dbHelper.updateList(list);
    await loadLists();
  }

  Future<void> archiveList(GroceryList list) async {
    final updatedList = GroceryList(
      id: list.id,
      title: list.title,
      createdAt: list.createdAt,
      isArchived: 1,
      completedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _dbHelper.updateList(updatedList);
    await loadLists();
  }

  Future<void> unarchiveList(GroceryList list) async {
    final updatedList = GroceryList(
      id: list.id,
      title: list.title,
      createdAt: list.createdAt,
      isArchived: 0,
      completedAt: null,
    );
    await _dbHelper.updateList(updatedList);
    await loadLists();
  }

  Future<void> deleteList(int id) async {
    await _dbHelper.deleteList(id);
    await loadLists();
  }

  Future<List<GroceryItem>> getItems(int listId) async {
    return await _dbHelper.getItemsByList(listId);
  }

  Future<void> addItem(GroceryItem item) async {
    await _dbHelper.insertItem(item);
  }

  Future<void> updateItem(GroceryItem item) async {
    await _dbHelper.updateItem(item);
  }

  Future<void> deleteItem(int id) async {
    await _dbHelper.deleteItem(id);
  }

  Future<void> toggleItemDone(GroceryItem item) async {
    final updatedItem = GroceryItem(
      id: item.id,
      listId: item.listId,
      name: item.name,
      qty: item.qty,
      unit: item.unit,
      categoryId: item.categoryId,
      note: item.note,
      priority: item.priority,
      isDone: item.isDone == 1 ? 0 : 1,
      createdAt: item.createdAt,
    );
    await _dbHelper.updateItem(updatedItem);
  }
}
