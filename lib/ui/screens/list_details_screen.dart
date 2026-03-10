import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/grocery_list_model.dart';
import '../../data/models/grocery_item_model.dart';
import '../../data/models/category_model.dart';
import '../../data/repository/grocery_repository.dart';

class ListDetailsScreen extends StatefulWidget {
  final GroceryList groceryList;

  const ListDetailsScreen({super.key, required this.groceryList});

  @override
  State<ListDetailsScreen> createState() => _ListDetailsScreenState();
}

class _ListDetailsScreenState extends State<ListDetailsScreen> {
  List<GroceryItem> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final items = await Provider.of<GroceryRepository>(context, listen: false)
        .getItems(widget.groceryList.id!);
    setState(() {
      _items = items;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.groceryList.title),
        actions: [
          if (widget.groceryList.isArchived == 0)
            IconButton(
              icon: const Icon(Icons.done_all),
              onPressed: () {
                Provider.of<GroceryRepository>(context, listen: false)
                    .archiveList(widget.groceryList);
                Navigator.pop(context);
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    return _buildItemTile(item);
                  },
                ),
      floatingActionButton: widget.groceryList.isArchived == 0
          ? FloatingActionButton(
              onPressed: () => _showItemBottomSheet(context),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.add_shopping_cart, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text('No items yet. Tap + to add.', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildItemTile(GroceryItem item) {
    final categories = Provider.of<GroceryRepository>(context, listen: false).categories;
    final category = categories.firstWhere((c) => c.id == item.categoryId,
        orElse: () => CategoryModel(name: 'Unknown', color: 0xFF9E9E9E));

    return Dismissible(
      key: Key(item.id.toString()),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) async {
        await Provider.of<GroceryRepository>(context, listen: false).deleteItem(item.id!);
        _loadItems();
      },
      child: ListTile(
        leading: Checkbox(
          value: item.isDone == 1,
          onChanged: (val) async {
            await Provider.of<GroceryRepository>(context, listen: false).toggleItemDone(item);
            _loadItems();
          },
        ),
        title: Text(
          item.name,
          style: TextStyle(
            decoration: item.isDone == 1 ? TextDecoration.lineThrough : null,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text('${item.qty} ${item.unit} • ${category.name}'),
        trailing: _getPriorityChip(item.priority),
        onTap: () => _showItemBottomSheet(context, item: item),
      ),
    );
  }

  Widget _getPriorityChip(int priority) {
    Color color;
    String label;
    switch (priority) {
      case 3:
        color = Colors.red;
        label = 'High';
        break;
      case 2:
        color = Colors.orange;
        label = 'Medium';
        break;
      default:
        color = Colors.green;
        label = 'Low';
    }
    return Chip(
      label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 10)),
      backgroundColor: color,
      padding: EdgeInsets.zero,
    );
  }

  void _showItemBottomSheet(BuildContext context, {GroceryItem? item}) {
    final nameController = TextEditingController(text: item?.name ?? '');
    final qtyController = TextEditingController(text: item?.qty.toString() ?? '1');
    final noteController = TextEditingController(text: item?.note ?? '');
    String selectedUnit = item?.unit ?? 'pcs';
    int selectedCategoryId = item?.categoryId ?? 1;
    int selectedPriority = item?.priority ?? 1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item == null ? 'Add Item' : 'Edit Item', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Item Name', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: qtyController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Qty', border: OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        value: selectedUnit,
                        decoration: const InputDecoration(labelText: 'Unit', border: OutlineInputBorder()),
                        items: ['pcs', 'kg', 'g', 'L', 'ml', 'pkt']
                            .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                            .toList(),
                        onChanged: (val) => setModalState(() => selectedUnit = val!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: selectedCategoryId,
                  decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                  items: Provider.of<GroceryRepository>(context, listen: false)
                      .categories
                      .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                      .toList(),
                  onChanged: (val) => setModalState(() => selectedCategoryId = val!),
                ),
                const SizedBox(height: 12),
                const Text('Priority', style: TextStyle(fontWeight: FontWeight.bold)),
                Row(
                  children: [1, 2, 3].map((p) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(p == 1 ? 'Low' : p == 2 ? 'Medium' : 'High'),
                        selected: selectedPriority == p,
                        onSelected: (selected) {
                          if (selected) setModalState(() => selectedPriority = p);
                        },
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(labelText: 'Note (Optional)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (nameController.text.isEmpty) return;
                      
                      final newItem = GroceryItem(
                        id: item?.id,
                        listId: widget.groceryList.id!,
                        name: nameController.text,
                        qty: double.tryParse(qtyController.text) ?? 1.0,
                        unit: selectedUnit,
                        categoryId: selectedCategoryId,
                        note: noteController.text,
                        priority: selectedPriority,
                        isDone: item?.isDone ?? 0,
                        createdAt: item?.createdAt ?? DateTime.now().millisecondsSinceEpoch,
                      );

                      if (item == null) {
                        await Provider.of<GroceryRepository>(context, listen: false).addItem(newItem);
                      } else {
                        await Provider.of<GroceryRepository>(context, listen: false).updateItem(newItem);
                      }
                      
                      if (mounted) {
                        _loadItems();
                        Navigator.pop(context);
                      }
                    },
                    child: Text(item == null ? 'Add' : 'Update'),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
