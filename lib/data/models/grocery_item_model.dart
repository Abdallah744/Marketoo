class GroceryItem {
  final int? id;
  final int listId;
  final String name;
  final double qty;
  final String unit;
  final int categoryId;
  final String? note;
  final int priority;
  final int isDone;
  final int createdAt;

  GroceryItem({
    this.id,
    required this.listId,
    required this.name,
    required this.qty,
    required this.unit,
    required this.categoryId,
    this.note,
    this.priority = 1,
    this.isDone = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'listId': listId,
      'name': name,
      'qty': qty,
      'unit': unit,
      'categoryId': categoryId,
      'note': note,
      'priority': priority,
      'isDone': isDone,
      'createdAt': createdAt,
    };
  }

  factory GroceryItem.fromMap(Map<String, dynamic> map) {
    return GroceryItem(
      id: map['id'],
      listId: map['listId'],
      name: map['name'],
      qty: map['qty'],
      unit: map['unit'],
      categoryId: map['categoryId'],
      note: map['note'],
      priority: map['priority'],
      isDone: map['isDone'],
      createdAt: map['createdAt'],
    );
  }
}
