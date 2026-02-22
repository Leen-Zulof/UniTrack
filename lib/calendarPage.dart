import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:unitrack_project/calendarDrawer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:table_calendar/table_calendar.dart';
import 'app_string.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _currentMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selectedDate = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  // Updated logic to combine Tasks and Recurring Schedules
  Map<DateTime, List<String>> _eventsFromDocs(
      List<QueryDocumentSnapshot> taskDocs, 
      List<QueryDocumentSnapshot> scheduleDocs) {
    
    final map = <DateTime, List<String>>{};

    // 1. Process Regular Tasks
    for (final d in taskDocs) {
      final data = d.data() as Map<String, dynamic>;
      final due = data['dueDate'];
      final title = data['title'] ?? 'No title';

      DateTime? dt;
      if (due is Timestamp) dt = due.toDate();
      if (dt == null) continue;

      final key = _dateOnly(dt);
      map.putIfAbsent(key, () => []).add("📌 $title");
    }

    // 2. Process Recurring Semester Schedules
    for (final d in scheduleDocs) {
      final data = d.data() as Map<String, dynamic>;
      final DateTime start = (data['startDate'] as Timestamp).toDate();
      final DateTime end = (data['endDate'] as Timestamp).toDate();
      final List days = data['days'] ?? [];
      final List lectures = data['lectures'] ?? [];

      // Loop through every day in the semester range
      for (DateTime date = start; 
           date.isBefore(end.add(const Duration(days: 1))); 
           date = date.add(const Duration(days: 1))) {
        
        String weekdayName = DateFormat('E').format(date); // e.g. "Mon"

        if (days.contains(weekdayName)) {
          final key = _dateOnly(date);
          for (var L in lectures) {
            map.putIfAbsent(key, () => []).add("🎓 ${L['name']} (${L['time']})");
          }
        }
      }
    }
    return map;
  }
  String toArabicNumbers(int number) {
    String input = number.toString();
    List english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    List arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    for (int i = 0; i < english.length; i++) {
      input = input.replaceAll(english[i], arabic[i]);
    }
    return input;
  }

  @override
  Widget build(BuildContext context) {
    final firstDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(_currentMonth.year, _currentMonth.month);
    final startWeekday = firstDayOfMonth.weekday % 7; 
    final totalCells = daysInMonth + startWeekday;

    final _selectedDateOnly = _dateOnly(_selectedDate);
    final int weekdayIndex = _selectedDateOnly.weekday % 7;
    final DateTime weekStart = _selectedDateOnly.subtract(Duration(days: weekdayIndex));

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, 'addSchedulePage'),
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      drawer: CalendarDrawer(
        onFormatSelected: (format) => setState(() => _calendarFormat = format),
      ),
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text(AppStrings.tr(context, 'calendar_title')),
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => setState(() => _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1)),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed: () => setState(() => _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1)),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),
            Text(
              DateFormat('MMMM yyyy', Localizations.localeOf(context).languageCode).format(_currentMonth),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [AppStrings.tr(context, 'sun'), AppStrings.tr(context, 'mon'), AppStrings.tr(context, 'tue'), AppStrings.tr(context, 'wed'), AppStrings.tr(context, 'thu'), AppStrings.tr(context, 'fri'), AppStrings.tr(context, 'sat')]
                  .map((d) => Expanded(child: Center(child: Text(d, style: const TextStyle(fontWeight: FontWeight.bold)))))
                  .toList(),
            ),
            const SizedBox(height: 5),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                // Stream 1: Tasks
                stream: FirebaseFirestore.instance
                    .collection('Tasks')
                    .where('userId', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                    .snapshots(),
                builder: (context, taskSnap) {
                  return StreamBuilder<QuerySnapshot>(
                    // Stream 2: Schedules
                    stream: FirebaseFirestore.instance
                        .collection('Schedules')
                        .where('userId', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                        .snapshots(),
                    builder: (context, scheduleSnap) {
                      
                      final eventsMap = _eventsFromDocs(
                        taskSnap.hasData ? taskSnap.data!.docs : [],
                        scheduleSnap.hasData ? scheduleSnap.data!.docs : []
                      );

                      return GridView.builder(
                        padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 12),
                        itemCount: _calendarFormat == CalendarFormat.month
                            ? totalCells
                            : (_calendarFormat == CalendarFormat.week ? 7 : 14),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          childAspectRatio: 0.60, // Adjusted to prevent text overflow
                          mainAxisSpacing: 4,
                          crossAxisSpacing: 4,
                        ),
                        itemBuilder: (context, index) {
                          DateTime date;
                          int displayDay;

                          if (_calendarFormat == CalendarFormat.month) {
                            if (index < startWeekday) return Container();
                            displayDay = index - startWeekday + 1;
                            date = DateTime(_currentMonth.year, _currentMonth.month, displayDay);
                          } else {
                            date = weekStart.add(Duration(days: index));
                            displayDay = date.day;
                          }

                          final todayEvents = eventsMap[_dateOnly(date)] ?? [];
                          final isSelected = _dateOnly(date) == _selectedDateOnly;
                          final isInCurrentMonth = date.month == _currentMonth.month;
                          final String myLocale = Localizations.localeOf(context).languageCode;

                          return GestureDetector(
                            onTap: () {
                              setState(() => _selectedDate = date);
                              _showEventDialog(context, date, todayEvents);
                            },
                            child: Container(
                              margin: const EdgeInsets.all(2),
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.blue.withOpacity(0.1) : Colors.transparent,
                                border: Border.all(
                                  color: isSelected ? Colors.blue : Colors.grey.shade300,
                                  width: isSelected ? 1.5 : 0.5,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(myLocale == 'ar' ? toArabicNumbers(displayDay) : displayDay.toString(),style: TextStyle(fontWeight: FontWeight.bold,fontSize: 12,color: isInCurrentMonth ? null : Colors.grey,),),
                                  const SizedBox(height: 2),
                                  Expanded(
                                    child: ListView(
                                      physics: const NeverScrollableScrollPhysics(),
                                      children: todayEvents.take(2).map((e) => Text(
                                        e,
                                        style: const TextStyle(fontSize: 8, overflow: TextOverflow.ellipsis),
                                        maxLines: 1,
                                      )).toList(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEventDialog(BuildContext context, DateTime date, List<String> events) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(DateFormat('EEEE, MMM d', Localizations.localeOf(context).languageCode).format(date)),
        content: events.isEmpty 
            ? Text(AppStrings.tr(context, 'no_events')) 
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: events.length,
                  itemBuilder: (context, i) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(events[i], style: const TextStyle(fontSize: 16)),
                  ),
                ),
              ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(AppStrings.tr(context, 'close')))],
      ),
    );
  }
}