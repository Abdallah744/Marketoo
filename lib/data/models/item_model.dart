class ItemModel {
  String? itemName;
  String? itemQuantity;
  ItemModel({required this.itemName, required this.itemQuantity});
  Map<String, dynamic> toMap(){
    return {
      'item_name': itemName,
      'item_quantity': itemQuantity,
    };
  }
}