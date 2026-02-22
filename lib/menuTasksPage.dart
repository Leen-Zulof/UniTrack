import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'notifications.dart';
import 'addPage.dart'; 
import 'addSchedulePage.dart';
import 'app_string.dart';

class MenuTasksPage extends StatefulWidget {
  const MenuTasksPage({super.key});

  @override
  State<MenuTasksPage> createState() => _MenuTasksPageState();
}

class _MenuTasksPageState extends State<MenuTasksPage> {
  String? taskType;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is String) {
      taskType = args.toLowerCase();
    }
  }

  Future<List<QueryDocumentSnapshot>> _fetchData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    if (taskType == 'classes') {
      final snapshot = await FirebaseFirestore.instance
          .collection('Schedules')
          .where('userId', isEqualTo: user.uid)
          .get();
      return snapshot.docs;
    } else {
      final snapshot = await FirebaseFirestore.instance
          .collection('Tasks')
          .where('userId', isEqualTo: user.uid)
          .orderBy('dueDate', descending: false)
          .get();

      if (taskType != null) {
        final wanted = taskType!.toLowerCase();
        return snapshot.docs.where((d) {
          final data = d.data() as Map<String, dynamic>;
          final type = (data['type'] ?? '').toString().toLowerCase();
          return type == wanted;
        }).toList();
      }
      return snapshot.docs;
    }
  }

  @override
  Widget build(BuildContext context) {
    final typeDisplayName = taskType != null
        ? '${taskType![0].toUpperCase()}${taskType!.substring(1)}'
        : 'Tasks';

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.tr(context, taskType ?? 'tasks'))),
      body: FutureBuilder<List<QueryDocumentSnapshot>>(
        future: _fetchData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('${AppStrings.tr(context, 'error_loading')} ${snapshot.error}'));
          }

          final docs = snapshot.data ?? [];

          if (docs.isEmpty) {
            return Center(
              child: Text('${AppStrings.tr(context, 'no_items_found')} ${AppStrings.tr(context, taskType ?? 'tasks')}',
                  style: const TextStyle(fontSize: 18)),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final d = docs[index];
              final data = d.data() as Map<String, dynamic>;

              // --- CASE 1: UI for CLASSES (Schedules) ---
              if (taskType == 'classes') {
                final List lectures = data['lectures'] ?? [];
                final List days = data['days'] ?? [];
                DateTime? start;
                DateTime? end;
                
                try {
                  if (data['startDate'] is Timestamp) start = (data['startDate'] as Timestamp).toDate();
                  if (data['endDate'] is Timestamp) end = (data['endDate'] as Timestamp).toDate();
                } catch (e) {
                  debugPrint("Error parsing schedule dates: $e");
                }
                
                if (start == null || end == null) {
                  return const SizedBox();
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ExpansionTile(
                    leading: const Icon(Icons.class_, color: Colors.blueAccent),
                    title: Text(AppStrings.tr(context, 'semester_schedule'), style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(AppStrings.tr(context, "${DateFormat('MMM d').format(start)}" +" - ${DateFormat('MMM d').format(end)}\n" + AppStrings.tr(context, 'days_label') + ": ${days.join(', ')}" )),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // EDIT BUTTON FOR SCHEDULE
                        IconButton(
                          icon: const Icon(Icons.edit_calendar, color: Colors.blueAccent),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AddSchedulePage(),
                              settings: RouteSettings(arguments: d),
                            ),
                          ).then((_) => setState(() {})), // Refresh on return
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          onPressed: () => _deleteItem(d.id, 'Schedules'),
                        ),
                      ],
                    ),
                    children: lectures.map<Widget>((L) {
                      return ListTile(
                        dense: true,
                        title: Text(L['name'], style: const TextStyle(fontWeight: FontWeight.w500)),
                        trailing: Text(L['time'], style: const TextStyle(color: Colors.blueGrey)),
                      );
                    }).toList(),
                  ),
                );
              }

              // --- CASE 2: UI for TASKS/EXAMS/ETC ---
              final title = data['title'] ?? AppStrings.tr(context, 'no_title');
              final details = data['details'] ?? '';
              final type = (data['type'] ?? '').toString();
              final due = data['dueDate'];
              DateTime? dueDate;
              try {
                if (due is Timestamp) dueDate = due.toDate();
              } catch (e) {
                debugPrint("Error parsing dueDate in menu: $e");
                dueDate = null;
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(type.isNotEmpty ? '$type • $details' : details),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (dueDate != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: Text(AppStrings.tr(context, DateFormat('d MMM').format(dueDate)), style: const TextStyle(fontSize: 12)),
                        ),
                      // EDIT BUTTON FOR TASKS
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: Colors.blueAccent),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddPage(),
                            settings: RouteSettings(arguments: d),
                          ),
                        ).then((_) => setState(() {})), // Refresh on return
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        onPressed: () => _deleteItem(d.id, 'Tasks', notificationId: data['notificationId']),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _deleteItem(String docId, String collection, {int? notificationId}) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.tr(context, 'delete_confirm_title')),
        content: Text(AppStrings.tr(context, 'delete_confirm_body') + " $collection?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppStrings.tr(context, 'cancel'))),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStrings.tr(context, 'delete'), style: const TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (notificationId != null) {
        await Notifications.cancel(notificationId);
      }
      await FirebaseFirestore.instance.collection(collection).doc(docId).delete();
      if (mounted) setState(() {});
    }
  }
}