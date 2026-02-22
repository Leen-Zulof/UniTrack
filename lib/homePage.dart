import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'notifications.dart';
import 'app_theme.dart';
import 'addPage.dart';
import 'addSchedulePage.dart';
import 'app_string.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DateTime now = DateTime.now();
  String selectedCategory = 'All';

  // Helper to check if a task is due today
  bool _isTodayTask(dynamic dueDate) {
    try {
      if (dueDate == null) return false;
      DateTime taskDate;
      if (dueDate is Timestamp) {
        taskDate = dueDate.toDate();
      } else if (dueDate is DateTime) {
        taskDate = dueDate;
      } else {
        return false;
      }

      final todayStart = DateTime(now.year, now.month, now.day);
      final todayEnd = todayStart.add(const Duration(days: 1));
      return taskDate.isAfter(todayStart) && taskDate.isBefore(todayEnd);
    } catch (e) {
      debugPrint("Error checking task date: $e");
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    
    // Safety check for Auth
    if (userId == null) {
      return const Scaffold(body: Center(child: Text('Not authenticated')));
    }

    // Safety check for Localization/Date formatting
    String day = "Today";
    String date = "";
    try {
      final String locale = Localizations.localeOf(context).languageCode;
      day = DateFormat('EEEE', locale).format(DateTime.now());
      date = DateFormat('dd MMMM yyyy', locale).format(DateTime.now());
    } catch (e) {
      debugPrint("DateFormat Error: $e");
    }

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Center(
          child: Column(
            children: [
              Text(day, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              if (date.isNotEmpty)
                Text(date, style: const TextStyle(fontSize: 14, color: Colors.white)),
            ],
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async => setState(() => now = DateTime.now()),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _buildCategoryButtons(userId),
              const SizedBox(height: 25),
              
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  '${AppStrings.tr(context, 'todays') ?? 'Today\'s'} ${AppStrings.tr(context, selectedCategory.toLowerCase()) ?? selectedCategory}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 15),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    if (selectedCategory == 'All' || selectedCategory == 'classes')
                      _buildClassesSection(userId),
                    if (selectedCategory != 'classes')
                      _buildTasksSection(userId),
                    if (selectedCategory == 'All')
                      _buildGlobalEmptyState(userId),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // --- CATEGORY BUTTONS ---
  Widget _buildCategoryButtons(String userId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('Tasks')
          .where('userId', isEqualTo: userId)
          .snapshots(),
      builder: (context, taskSnapshot) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('Schedules')
              .where('userId', isEqualTo: userId)
              .snapshots(),
          builder: (context, scheduleSnapshot) {
            int tasks = 0, exams = 0, classesCount = 0, projects = 0, meetings = 0, reminders = 0;

            if (taskSnapshot.hasData) {
              for (final d in taskSnapshot.data!.docs) {
                final data = d.data() as Map<String, dynamic>? ?? {};
                final t = data['type']?.toString().toLowerCase();
                if (t == 'exams') exams++;
                else if (t == 'projects') projects++;
                else if (t == 'meetings') meetings++;
                else if (t == 'reminders') reminders++;
                else tasks++;
              }
            }
            if (scheduleSnapshot.hasData) {
              classesCount = scheduleSnapshot.data!.docs.length;
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _buildCategoryButton(AppStrings.tr(context, 'all') ?? 'All', (taskSnapshot.data?.docs.length ?? 0) + classesCount, 'All'),
                  _buildCategoryButton(AppStrings.tr(context, 'tasks') ?? 'Tasks', tasks, 'tasks'),
                  _buildCategoryButton(AppStrings.tr(context, 'exams') ?? 'Exams', exams, 'exams'),
                  _buildCategoryButton(AppStrings.tr(context, 'classes') ?? 'Classes', classesCount, 'classes'),
                  _buildCategoryButton(AppStrings.tr(context, 'projects') ?? 'Projects', projects, 'projects'),
                  _buildCategoryButton(AppStrings.tr(context, 'meetings') ?? 'Meetings', meetings, 'meetings'),
                  _buildCategoryButton(AppStrings.tr(context, 'reminders') ?? 'Reminders', reminders, 'reminders'),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- TASKS SECTION ---
  Widget _buildTasksSection(String userId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('Tasks')
          .where('userId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const SizedBox();
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        try {
          List<DocumentSnapshot> filteredDocs = snapshot.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>? ?? {};
            if (!_isTodayTask(data['dueDate'])) return false;
            if (selectedCategory == 'All') return true;
            return (data['type'] ?? '').toString().toLowerCase() == selectedCategory.toLowerCase();
          }).toList();

          // SAFE SORTING
          filteredDocs.sort((a, b) {
            final dataA = a.data() as Map<String, dynamic>? ?? {};
            final dataB = b.data() as Map<String, dynamic>? ?? {};
            final t1 = (dataA['dueDate'] as Timestamp?) ?? Timestamp.now();
            final t2 = (dataB['dueDate'] as Timestamp?) ?? Timestamp.now();
            return t1.compareTo(t2);
          });

          if (filteredDocs.isEmpty) {
            return (selectedCategory == 'All') ? const SizedBox() : _buildEmptyState("${AppStrings.tr(context, 'no_tasks') ?? 'No tasks'}");
          }

          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredDocs.length,
            itemBuilder: (context, index) => _buildTaskCard(filteredDocs[index]),
          );
        } catch (e) {
          debugPrint("HomePage Tasks Error: $e");
          return const SizedBox();
        }
      },
    );
  }

  // --- TASK CARD ---
  Widget _buildTaskCard(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final String title = data['title']?.toString() ?? "Untitled";
    final String type = data['type']?.toString() ?? "";
    final dynamic due = data['dueDate'];
    DateTime? dueDate = (due is Timestamp) ? due.toDate() : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          type.isNotEmpty ? type[0].toUpperCase() + type.substring(1) : 'Task',
          style: TextStyle(color: Colors.blueGrey[400]),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dueDate != null)
              Text(DateFormat('h:mm a').format(dueDate),
                  style: const TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.blueAccent, size: 22),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddPage(),
                  settings: RouteSettings(arguments: doc),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
              onPressed: () => _deleteTask(doc.id, data['notificationId'] as int?),
            ),
          ],
        ),
      ),
    );
  }

  // --- CLASSES SECTION ---
  Widget _buildClassesSection(String userId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('Schedules')
          .where('userId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError || !snapshot.hasData) return const SizedBox();

        try {
          final String todayShort = DateFormat('E').format(DateTime.now());
          final docs = snapshot.data!.docs.where((d) {
            final data = d.data() as Map<String, dynamic>? ?? {};
            final List days = data['days'] ?? [];
            return days.contains(todayShort);
          }).toList();

          if (docs.isEmpty) {
            return (selectedCategory == 'classes')
                ? _buildEmptyState(AppStrings.tr(context, 'no_classes') ?? "No classes today")
                : const SizedBox();
          }

          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>? ?? {};
              final List lectures = data['lectures'] ?? [];
              return Column(
                children: [
                  _buildScheduleHeader(docs[index]),
                  ...lectures.map((l) => _buildClassCard(l as Map<String, dynamic>)).toList(),
                ],
              );
            },
          );
        } catch (e) {
          return const SizedBox();
        }
      },
    );
  }

  // --- UI COMPONENTS ---
  Widget _buildCategoryButton(String label, int count, String categoryKey) {
    bool isSelected = selectedCategory.toLowerCase() == categoryKey.toLowerCase();
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: ElevatedButton(
        onPressed: () => setState(() => selectedCategory = categoryKey),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? const Color.fromARGB(255, 30, 70, 110) : const Color.fromARGB(255, 55, 112, 159),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text('$count $label'),
      ),
    );
  }

  Widget _buildClassCard(Map<String, dynamic> l) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: const CircleAvatar(backgroundColor: Colors.blue, child: Icon(Icons.school, color: Colors.white, size: 20)),
        title: Text(l['name']?.toString() ?? 'Class', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(AppStrings.tr(context, 'semester_lecture') ?? 'Lecture'),
        trailing: Text(l['time']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
      ),
    );
  }

  Widget _buildScheduleHeader(DocumentSnapshot doc) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton.icon(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddSchedulePage(), settings: RouteSettings(arguments: doc))),
        icon: const Icon(Icons.edit_calendar, size: 16),
        label: Text(AppStrings.tr(context, 'edit_schedule') ?? 'Edit'),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.event_available, size: 50, color: Colors.grey[400]),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600], fontSize: 16, fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }

  Widget _buildGlobalEmptyState(String userId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('Tasks').where('userId', isEqualTo: userId).snapshots(),
      builder: (context, taskSnap) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('Schedules').where('userId', isEqualTo: userId).snapshots(),
          builder: (context, schedSnap) {
            final String todayShort = DateFormat('E').format(DateTime.now());
            bool noClasses = true;
            if (schedSnap.hasData) {
              noClasses = !schedSnap.data!.docs.any((d) => (d.data() as Map<String, dynamic>? ?? {})['days']?.contains(todayShort) ?? false);
            }
            bool noTasks = true;
            if (taskSnap.hasData) {
              noTasks = !taskSnap.data!.docs.any((d) => _isTodayTask((d.data() as Map<String, dynamic>? ?? {})['dueDate']));
            }
            if (noClasses && noTasks) return _buildEmptyState(AppStrings.tr(context, 'clear_schedule') ?? "Nothing scheduled for today!");
            return const SizedBox();
          },
        );
      },
    );
  }

  Future<void> _deleteTask(String docId, int? notifId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.tr(context, 'delete_task') ?? 'Delete'),
        content: Text(AppStrings.tr(context, 'delete_confirm') ?? 'Are you sure?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppStrings.tr(context, 'cancel') ?? 'No')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(AppStrings.tr(context, 'delete') ?? 'Yes', style: const TextStyle(color: Colors.redAccent))),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        if (notifId != null) await Notifications.cancel(notifId);
        await FirebaseFirestore.instance.collection('Tasks').doc(docId).delete();
      } catch (e) {
        debugPrint("Error deleting: $e");
      }
    }
  }
}