class GroceryList {
  final int? id;
  final String title;
  final int createdAt;
  final int isArchived;
  final int? completedAt;

  GroceryList({
    this.id,
    required this.title,
    required this.createdAt,
    this.isArchived = 0,
    this.completedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'createdAt': createdAt,
      'isArchived': isArchived,
      'completedAt': completedAt,
    };
  }

  factory GroceryList.fromMap(Map<String, dynamic> map) {
    return GroceryList(
      id: map['id'],
      title: map['title'],
      createdAt: map['createdAt'],
      isArchived: map['isArchived'],
      completedAt: map['completedAt'],
    );
  }
}
