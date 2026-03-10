import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../utils/constance/constants_widget.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    // Calling Provider.of here with listen: true (default) ensures the
    // widget rebuilds when themeProvider.notifyListeners() is called.
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Appearance',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SwitchListTile(
              title: const Text('Dark Mode'),
              subtitle: const Text('Toggle between light and dark themes'),
              value: themeProvider.isDark,
              onChanged: (value) {
                // IMPORTANT: Use listen: false inside event handlers/callbacks.
                setState(() {
                  Provider.of<ThemeProvider>(
                    context,
                    listen: false,
                  ).toggleTheme();
                });
              },
            ),
            const Divider(),
            const SizedBox(height: 16),
            const Text(
              'Preferences',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            ListTile(
              title: const Text('Default Item Sort'),
              subtitle: Text('Current: ${themeProvider.defaultSort}'),
              trailing: DropdownButton<String>(
                value: themeProvider.defaultSort,
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    // Use listen: false here as well.
                    setState(() {
                      Provider.of<ThemeProvider>(
                        context,
                        listen: false,
                      ).setDefaultSort(newValue);
                    });
                  }
                },
                items: themeProvider.sortOptions.map<DropdownMenuItem<String>>((
                  String value,
                ) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
              ),
            ),
            const Divider(),
            const SizedBox(height: 24),
            const Center(
              child: Text(
                'Smart Grocery Planner v1.0.0',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
