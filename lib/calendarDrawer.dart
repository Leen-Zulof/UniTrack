import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'app_string.dart';

class CalendarDrawer extends StatelessWidget {
  final Function(CalendarFormat) onFormatSelected;
  const CalendarDrawer({super.key, required this.onFormatSelected});
  
  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero, 
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Colors.blueAccent,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.calendar_today, color: Colors.white, size: 40),
                SizedBox(height: 10),
                Text(
                  AppStrings.tr(context, 'calendar_drawer_title'),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  AppStrings.tr(context, 'select_view'),
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(left: 16, top: 10, bottom: 5),
            child: Text(
              AppStrings.tr(context, 'view_options'),
              style: TextStyle(
                color: isDarkMode ? Colors.grey[400] : Colors.grey[700],
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          
          const Divider(),

          ListTile(
            leading: const Icon(Icons.calendar_month, color: Colors.white),
            title: Text(AppStrings.tr(context, 'month_view')),
            onTap: () {
              onFormatSelected(CalendarFormat.month);
              Navigator.pop(context);
            },
          ),

          ListTile(
            leading: const Icon(Icons.calendar_view_week, color: Colors.white),
            title: Text(AppStrings.tr(context, 'week_view')),
            onTap: () {
              onFormatSelected(CalendarFormat.week);
              Navigator.pop(context);
            },
          ),

          ListTile(
            leading: const Icon(Icons.calendar_today, color: Colors.white),
            title: Text(AppStrings.tr(context, 'two_weeks_view')),
            onTap: () {
              onFormatSelected(CalendarFormat.twoWeeks);
              Navigator.pop(context);
            },
          ),
          
          const Divider(), 
        ],
      ),
    );
  }
}