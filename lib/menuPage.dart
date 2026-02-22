import 'package:flutter/material.dart';
import 'package:unitrack_project/menuTasksPage.dart';
import 'app_string.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.tr(context, 'nav_menu')),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Expanded(
              child: GridView.count(
                padding: const EdgeInsets.all(20),
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  menuItem(context, "📋", AppStrings.tr(context, 'tasks'), type: "tasks"),
                  menuItem(context, "📚", AppStrings.tr(context, 'classes'), type: "classes"),
                  menuItem(context, "✍️", AppStrings.tr(context, 'exams'), type: "exams"),
                  menuItem(context, "🔔", AppStrings.tr(context, 'reminders'), type: "reminders"),
                  menuItem(context, "📁", AppStrings.tr(context, 'projects'), type: "projects"),
                  menuItem(context, "👥", AppStrings.tr(context, 'meetings'), type: "meetings"),
                  //menuItem(context, "⏳", "Focus Timer"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget menuItem(BuildContext context, String icon, String title, {required String type}) {
  final cardColor = Theme.of(context).cardColor;
  final textStyle = Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 13);

  return Card(
    color: cardColor,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    elevation: Theme.of(context).cardTheme.elevation ?? 2,
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.pushNamed(
          context,
          'menuTasks',
          arguments: type, // Pass the title as an argument
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              icon,
              style: const TextStyle(fontSize: 30),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textStyle,
            ),
          ],
        ),
      ),
    ),
  );
}
