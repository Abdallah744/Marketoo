import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/models/grocery_list_model.dart';
import '../../data/repository/grocery_repository.dart';
import 'list_details_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Marketoo',
          style: TextStyle(fontSize: 20, color: Colors.deepOrange),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.deepOrange,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.green,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildListTab(isActive: true),
          _buildListTab(isActive: false),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateListDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildListTab({required bool isActive}) {
    return Consumer<GroceryRepository>(
      builder: (context, repository, child) {
        final lists = isActive
            ? repository.activeLists
            : repository.historyLists;

        if (lists.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isActive ? Icons.shopping_basket_outlined : Icons.history,
                  size: 64,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                Text(
                  isActive ? 'No active lists. Create one!' : 'No history yet.',
                  style: const TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: lists.length,
          itemBuilder: (context, index) {
            final list = lists[index];
            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                title: Text(
                  list.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Created: ${DateFormat.yMMMd().format(DateTime.fromMillisecondsSinceEpoch(list.createdAt))}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.edit,
                        color: Colors.orange,
                        size: 20,
                      ),
                      onPressed: () =>
                          _showCreateListDialog(context, list: list),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                        size: 20,
                      ),
                      onPressed: () => _showDeleteConfirmDialog(context, list),
                    ),
                    IconButton(
                      icon: Icon(
                        isActive ? Icons.archive_outlined : Icons.unarchive,
                        color: isActive ? Colors.blue : Colors.grey,
                        size: 20,
                      ),
                      onPressed: () => isActive
                          ? repository.archiveList(list)
                          : repository.unarchiveList(list),
                    ),
                  ],
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ListDetailsScreen(groceryList: list),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  void _showCreateListDialog(BuildContext context, {GroceryList? list}) {
    final controller = TextEditingController(text: list?.title ?? '');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(list == null ? 'New Grocery List' : 'Update List Name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'e.g., Weekly Shopping, Ramadan',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                if (list == null) {
                  Provider.of<GroceryRepository>(
                    context,
                    listen: false,
                  ).addList(controller.text);
                } else {
                  final updatedList = GroceryList(
                    id: list.id,
                    title: controller.text,
                    createdAt: list.createdAt,
                    isArchived: list.isArchived,
                    completedAt: list.completedAt,
                  );
                  Provider.of<GroceryRepository>(
                    context,
                    listen: false,
                  ).updateList(updatedList);
                }
                Navigator.pop(context);
              }
            },
            child: Text(list == null ? 'Create' : 'Update'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmDialog(BuildContext context, GroceryList list) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete List?'),
        content: Text(
          'Are you sure you want to delete "${list.title}"? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Provider.of<GroceryRepository>(
                context,
                listen: false,
              ).deleteList(list.id!);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
