class CategoryModel {
  final int? id;
  final String name;
  final int color;

  CategoryModel({this.id, required this.name, required this.color});

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'color': color};
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(id: map['id'], name: map['name'], color: map['color']);
  }
}
