import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'app_theme.dart';
import 'notifications.dart';
import 'app_string.dart';

class AddPage extends StatefulWidget {
  const AddPage({super.key});

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  TextEditingController taskController = TextEditingController();
  TextEditingController detailsController = TextEditingController();

  String? selectedType;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  DocumentSnapshot? editingDoc;

  final List<String> typeKeys = [
    'tasks', 'reminders', 'projects', 'meetings', 'exams', 'classes'
  ];

  // Helper to prevent null crashes
  String translate(BuildContext context, String key) {
    try {
      return AppStrings.tr(context, key) ?? key;
    } catch (e) {
      return key;
    }
  }

  // Clear fields helper
  void _clearFields() {
    taskController.clear();
    detailsController.clear();
    setState(() {
      selectedType = null;
      selectedDate = null;
      selectedTime = null;
      editingDoc = null; 
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args == null || args is! DocumentSnapshot || editingDoc != null) return;

    try {
      editingDoc = args;
      final rawData = editingDoc!.data();
      if (rawData == null || rawData is! Map<String, dynamic>) return;

      final data = rawData;
      taskController.text = (data['title'] ?? '').toString();
      detailsController.text = (data['details'] ?? '').toString();
      
      String? dbType = data['type']?.toString().toLowerCase();
      if (typeKeys.contains(dbType)) {
        selectedType = dbType;
      }

      if (data['dueDate'] != null && data['dueDate'] is Timestamp) {
        DateTime date = (data['dueDate'] as Timestamp).toDate();
        selectedDate = date;
        selectedTime = TimeOfDay(hour: date.hour, minute: date.minute);
      }
    } catch (e) {
      debugPrint("Error loading arguments: $e");
    }
  }

  Future pickDate(BuildContext context) async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) setState(() => selectedDate = date);
  }

  Future pickTime(BuildContext context) async {
    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );
    if (time != null) setState(() => selectedTime = time);
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = editingDoc != null;

    return Scaffold(
      appBar: AppBar(
        title: Center(
          child: Text(isEditing 
            ? translate(context, 'edit_task') 
            : translate(context, 'add_new')
          )
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(translate(context, 'title_label'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextFormField(
                controller: taskController,
                decoration: InputDecoration(hintText: translate(context, 'title_hint'), border: const OutlineInputBorder()),
              ),
              const SizedBox(height: 20),
              Text(translate(context, 'details_label'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextFormField(
                controller: detailsController,
                maxLines: 3,
                decoration: InputDecoration(hintText: translate(context, 'details_hint'), border: const OutlineInputBorder()),
              ),
              const SizedBox(height: 20),
              Text(translate(context, 'type_label'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: typeKeys.contains(selectedType) ? selectedType : null,
                decoration: InputDecoration(border: const OutlineInputBorder(), hintText: translate(context, 'select_type')),
                items: typeKeys.map((key) => DropdownMenuItem(value: key, child: Text(translate(context, key)))).toList(),
                onChanged: (value) => setState(() => selectedType = value),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildDateTimePicker(
                    translate(context, 'due_date'),
                    selectedDate == null ? translate(context, 'select_date') : DateFormat('d MMM yyyy').format(selectedDate!),
                    () => pickDate(context)
                  ),
                  _buildDateTimePicker(
                    translate(context, 'time_label'),
                    selectedTime == null ? translate(context, 'select_time') : selectedTime!.format(context),
                    () => pickTime(context)
                  ),
                ],
              ),
              const SizedBox(height: 50),
              Row(
                children: [
                  Expanded(child: _buildActionButton(translate(context, 'cancel'), Colors.grey, () => Navigator.pop(context))),
                  const SizedBox(width: 15),
                  Expanded(child: _buildActionButton(isEditing ? translate(context, 'update') : translate(context, 'save'), AppColors.accentBlue, _handleSave)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateTimePicker(String label, String value, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        InkWell(
          onTap: onTap,
          child: Container(
            width: 150,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
            decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(12)),
            child: Text(value, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(String label, Color color, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Future<void> _handleSave() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || selectedDate == null) return;

      DateTime fullDate = DateTime(
        selectedDate!.year,
        selectedDate!.month,
        selectedDate!.day,
        selectedTime?.hour ?? 0,
        selectedTime?.minute ?? 0,
      );

      final collection = FirebaseFirestore.instance.collection('Tasks');
      String docId;
      int notifId;

      if (editingDoc != null) {
        docId = editingDoc!.id;
        notifId = (editingDoc!.data() as Map<String, dynamic>)['notificationId'] ?? (docId.hashCode & 0x7FFFFFFF);
      } else {
        DocumentReference newDoc = collection.doc(); 
        docId = newDoc.id;
        notifId = docId.hashCode & 0x7FFFFFFF;
      }

      final taskData = {
        'title': taskController.text.trim().isEmpty ? "Untitled Task" : taskController.text.trim(),
        'details': detailsController.text.trim(),
        'type': selectedType,
        'dueDate': Timestamp.fromDate(fullDate),
        'userId': user.uid,
        'notificationId': notifId,
      };

      await collection.doc(docId).set(taskData, SetOptions(merge: true));

      if (fullDate.isAfter(DateTime.now())) {
        Notifications.showScheduledNotification(
          notifId,
          taskController.text.trim().isEmpty ? 'Task' : taskController.text.trim(),
          detailsController.text.trim(),
          selectedType == 'reminders' ? fullDate : fullDate.subtract(const Duration(minutes: 10)),
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(translate(context, editingDoc != null ? 'task_updated' : 'task_saved')))
      );

      // --- CLEAR FIELDS AFTER SUCCESSFUL SAVE ---
      _clearFields();

      await Future.delayed(const Duration(milliseconds: 200));
      
      if (mounted && Navigator.canPop(context)) {
        Navigator.pop(context);
      }

    } catch (e) {
      debugPrint("SAVE ERROR: $e");
    }
  }
}