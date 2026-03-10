import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget myDivider() => Padding(
  padding: EdgeInsetsDirectional.symmetric(horizontal: 10),
  child: Column(
    children: [
      SizedBox(height: 15),
      Container(height: 2, color: Colors.grey[300]),
      SizedBox(height: 15),
    ],
  ),
);

Widget dateTextFormField({
  required TextEditingController controller,
  required TextInputType type,
  Function? onSubmit,
  required Function onTap,
  String? hint,
  required String? Function(String?) validate,
  required String label,
  bool isClickable = true,
}) => TextFormField(
  decoration: InputDecoration(
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
    labelText: label,
    hintText: hint,
    suffix: Icon(Icons.calendar_month_outlined),
  ),
  keyboardType: type,
  onTap: onTap as void Function(),
  controller: controller,
  validator: validate,
);

class ThemeProvider with ChangeNotifier {
  bool _isDark = false;
  String _defaultSort = 'Date';

  bool get isDark => _isDark;
  String get defaultSort => _defaultSort;

  final List<String> sortOptions = ['Date', 'Priority', 'Category', 'Name'];

  ThemeProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark = prefs.getBool('isDark') ?? false;
    _defaultSort = prefs.getString('defaultSort') ?? 'Date';
    notifyListeners();
  }

  void toggleTheme() async {
    _isDark = !_isDark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', _isDark);
    notifyListeners();
  }

  void setDefaultSort(String value) async {
    _defaultSort = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('defaultSort', _defaultSort);
    notifyListeners();
  }
}

Widget defaultButton({
  Color background = Colors.blue,
  Color borderColor = Colors.white,
  double radius = 10.0,
  double width = 342,
  double height = 48,
  required Function() function,
  required String text,
}) => Container(
  width: width,
  height: height,
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    color: background,
    border: Border.all(color: borderColor, width: 1),
  ),
  child: MaterialButton(
    onPressed: function,
    child: Text(
      textAlign: TextAlign.center,
      text.toUpperCase(),
      style: TextStyle(
        color: borderColor,
        fontSize: 16.0,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
);
