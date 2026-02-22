import 'package:flutter/material.dart';
import 'addPage.dart';
import 'homePage.dart';
import 'calendarPage.dart';
import 'menuPage.dart';
import 'profilePage.dart';
import 'app_string.dart';

class UniTrack extends StatefulWidget {
  const UniTrack({super.key});

  @override
  State<UniTrack> createState() => _UniTrackState();
}

class _UniTrackState extends State<UniTrack> {
  int selectedIndex = 0;
  
 List<Widget> pages = [
  HomePage(),      
  CalendarPage(),
  AddPage(),
  MenuPage(),
  ProfilePage(),
];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        currentIndex: selectedIndex,
       selectedItemColor: Colors.purple,
       unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items:[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_filled),
            label: AppStrings.tr(context, 'nav_home'),
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon:  Icon(Icons.calendar_today),
            label: AppStrings.tr(context, 'nav_calendar'),
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.add_box_outlined),
            activeIcon:  Icon(Icons.add_box),
            label: AppStrings.tr(context, 'nav_add'),
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.apps),
            activeIcon: Icon(Icons.apps),
            label: AppStrings.tr(context, 'nav_menu'),
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: AppStrings.tr(context, 'nav_profile'),
          ),
        ],
      ),
      body: pages[selectedIndex],
    );
  }
}