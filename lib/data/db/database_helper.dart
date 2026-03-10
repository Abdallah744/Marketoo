import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/category_model.dart';
import '../models/grocery_item_model.dart';
import '../models/grocery_list_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'smart_grocery.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        color INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE lists (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        createdAt INTEGER,
        isArchived INTEGER DEFAULT 0,
        completedAt INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        listId INTEGER,
        name TEXT,
        qty REAL,
        unit TEXT,
        categoryId INTEGER,
        note TEXT,
        priority INTEGER,
        isDone INTEGER DEFAULT 0,
        createdAt INTEGER,
        FOREIGN KEY (listId) REFERENCES lists (id) ON DELETE CASCADE
      )
    ''');

    // Seed initial categories
    await db.insert('categories', {'name': 'Food', 'color': 0xFFFF5252});
    await db.insert('categories', {'name': 'Drinks', 'color': 0xFF448AFF});
    await db.insert('categories', {'name': 'Cleaning', 'color': 0xFF4CAF50});
    await db.insert('categories', {'name': 'Pharmacy', 'color': 0xFFFFC107});
    await db.insert('categories', {'name': 'Clothes', 'color': 0xFF9C27B0});
  }

  // Lists CRUD
  Future<int> insertList(GroceryList list) async {
    final db = await database;
    return await db.insert('lists', list.toMap());
  }

  Future<List<GroceryList>> getLists({bool archived = false}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'lists',
      where: 'isArchived = ?',
      whereArgs: [archived ? 1 : 0],
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) => GroceryList.fromMap(maps[i]));
  }

  Future<int> updateList(GroceryList list) async {
    final db = await database;
    return await db.update(
      'lists',
      list.toMap(),
      where: 'id = ?',
      whereArgs: [list.id],
    );
  }

  Future<int> deleteList(int id) async {
    final db = await database;
    return await db.delete('lists', where: 'id = ?', whereArgs: [id]);
  }

  // Items CRUD
  Future<int> insertItem(GroceryItem item) async {
    final db = await database;
    return await db.insert('items', item.toMap());
  }

  Future<List<GroceryItem>> getItemsByList(int listId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'items',
      where: 'listId = ?',
      whereArgs: [listId],
      orderBy: 'isDone ASC, priority DESC, createdAt DESC',
    );
    return List.generate(maps.length, (i) => GroceryItem.fromMap(maps[i]));
  }

  Future<int> updateItem(GroceryItem item) async {
    final db = await database;
    return await db.update(
      'items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteItem(int id) async {
    final db = await database;
    return await db.delete('items', where: 'id = ?', whereArgs: [id]);
  }

  // Categories
  Future<List<CategoryModel>> getCategories() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('categories');
    return List.generate(maps.length, (i) => CategoryModel.fromMap(maps[i]));
  }
}
