// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'item_model.dart';

class MarketDbModel {
  String listName;
  String itemDate;
  List<ItemModel> list;
  MarketDbModel({required this.listName, required this.itemDate, required this.list});
  Map<String, dynamic> toMap(){
    return {
      'list_name': listName,
      'item_date': itemDate,
      'item_list': list,
    };
  }
}

class CategoryModel {
  String? category;
  String? categoryImage;
  CategoryModel({this.category, this.categoryImage});
  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'category_image': categoryImage
    };
  }
}

List<CategoryModel> categories = [
  CategoryModel(category: 'Foods', categoryImage: 'assets/images/foods.png'),
  CategoryModel(category: 'Drinks', categoryImage: 'assets/images/drinks.jpg'),
  CategoryModel(category: 'Cleaning', categoryImage: 'assets/images/cleaning.jpg'),
  CategoryModel(category: 'Clothes', categoryImage: 'assets/images/clothes.jpg'),
];