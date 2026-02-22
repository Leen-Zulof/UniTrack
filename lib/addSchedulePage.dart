import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'app_string.dart';

class Lecture {
  TextEditingController nameController = TextEditingController();
  TimeOfDay? time;

  Lecture({this.time, String? name}) {
    if (name != null) nameController.text = name;
  }
}

class AddSchedulePage extends StatefulWidget {
  const AddSchedulePage({super.key});

  @override
  State<AddSchedulePage> createState() => _AddSchedulePageState();
}

class _AddSchedulePageState extends State<AddSchedulePage> {
  final _formKey = GlobalKey<FormState>();
  
  // NEW: Store the existing document if we are in EDIT mode
  DocumentSnapshot? editingDoc;
  
  DateTime? startDate;
  DateTime? endDate;
  List<String> selectedDays = [];
  List<Lecture> lectures = [Lecture()]; 

  // NEW: Detect if we are editing an existing schedule
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    
    // If arguments are passed and it's a DocumentSnapshot, fill the form
    if (args != null && args is DocumentSnapshot && editingDoc == null) {
      editingDoc = args;
      final data = editingDoc!.data() as Map<String, dynamic>;
      
      setState(() {
        startDate = (data['startDate'] as Timestamp).toDate();
        endDate = (data['endDate'] as Timestamp).toDate();
        selectedDays = List<String>.from(data['days'] ?? []);
        
        // Clear default lecture and load existing ones
        lectures = (data['lectures'] as List).map((l) {
          final timeParts = (l['time'] as String).split(':');
          return Lecture(
            name: l['name'],
            time: TimeOfDay(
              hour: int.parse(timeParts[0]), 
              minute: int.parse(timeParts[1])
            ),
          );
        }).toList();
      });
    }
  }

  Future<void> _pickDateRange() async {
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: (startDate != null && endDate != null) 
          ? DateTimeRange(start: startDate!, end: endDate!) 
          : null,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        startDate = picked.start;
        endDate = picked.end;
      });
    }
  }

  Future<void> _pickTime(int index) async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: lectures[index].time ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => lectures[index].time = picked);
    }
  }

  void _addLecture() {
    setState(() => lectures.add(Lecture()));
  }

  void _removeLecture(int index) {
    if (lectures.length > 1) {
      setState(() => lectures.removeAt(index));
    }
  }

  // UPDATED: Logic to either .add() or .update()
  void _saveSchedule() async {
    bool timesValid = lectures.every((l) => l.time != null);

    if (_formKey.currentState!.validate() && startDate != null && endDate != null && timesValid && selectedDays.isNotEmpty) {
      try {
        List<Map<String, dynamic>> lectureData = lectures.map((l) => {
          'name': l.nameController.text,
          'time': "${l.time!.hour.toString().padLeft(2, '0')}:${l.time!.minute.toString().padLeft(2, '0')}",
        }).toList();

        final payload = {
          'userId': FirebaseAuth.instance.currentUser?.uid,
          'startDate': startDate,
          'endDate': endDate,
          'days': selectedDays,
          'lectures': lectureData,
          'updatedAt': Timestamp.now(), // Track when it was last changed
        };

        if (editingDoc != null) {
          // UPDATE existing
          await FirebaseFirestore.instance
              .collection('Schedules')
              .doc(editingDoc!.id)
              .update(payload);
        } else {
          // ADD new
          payload['createdAt'] = Timestamp.now();
          await FirebaseFirestore.instance.collection('Schedules').add(payload);
        }
        
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.tr(context, 'error_msg') + ": $e")));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.tr(context, 'complete_fields_msg'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Change Title based on mode
    String titleText = editingDoc != null ? AppStrings.tr(context, 'edit_schedule') : AppStrings.tr(context, 'add_semester_title');
    
    final List<String> weekDays = [AppStrings.tr(context, 'mon'), AppStrings.tr(context, 'tue'), AppStrings.tr(context, 'wed'), AppStrings.tr(context, 'thu'), AppStrings.tr(context, 'fri'), AppStrings.tr(context, 'sat'), AppStrings.tr(context, 'sun')];

    return Scaffold(
      appBar: AppBar(title: Text(titleText)),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.tr(context, 'semester_period'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Card(
                  child: ListTile(
                    title: Text(startDate == null 
                      ? AppStrings.tr(context, 'select_date_range') 
                      : "${DateFormat('MMM d, yyyy').format(startDate!)} - ${DateFormat('MMM d, yyyy').format(endDate!)}"),
                    trailing: const Icon(Icons.calendar_month, color: Colors.blue),
                    onTap: _pickDateRange,
                  ),
                ),
                const SizedBox(height: 20),
                Text(AppStrings.tr(context, 'repeat_days'), style: TextStyle(fontWeight: FontWeight.bold)),
                Wrap(
                  spacing: 8,
                  children: weekDays.map((day) {
                    final isSelected = selectedDays.contains(day);
                    return FilterChip(
                      label: Text(day),
                      selected: isSelected,
                      onSelected: (val) {
                        setState(() {
                          val ? selectedDays.add(day) : selectedDays.remove(day);
                        });
                      },
                    );
                  }).toList(),
                ),
                const Divider(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppStrings.tr(context, 'lectures_label'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    TextButton.icon(
                      onPressed: _addLecture, 
                      icon: const Icon(Icons.add_circle_outline), 
                      label: Text(AppStrings.tr(context, 'add_lecture'))
                    ),
                  ],
                ),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: lectures.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              controller: lectures[index].nameController,
                              decoration: InputDecoration(labelText: AppStrings.tr(context, 'lecture_name_hint') + " ${index + 1}"),
                              validator: (v) => v!.isEmpty ? AppStrings.tr(context, 'required_field') : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: InkWell(
                              onTap: () => _pickTime(index),
                              child: InputDecorator(
                                decoration: InputDecoration(labelText: AppStrings.tr(context, 'time_label'), border: OutlineInputBorder()),
                                child: Text(lectures[index].time?.format(context) ?? "--:--"),
                              ),
                            ),
                          ),
                          if (lectures.length > 1)
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () => _removeLecture(index),
                            ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                    onPressed: _saveSchedule,
                    child: Text(editingDoc != null ? AppStrings.tr(context, 'update_schedule') : AppStrings.tr(context, 'save_full_schedule')),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}