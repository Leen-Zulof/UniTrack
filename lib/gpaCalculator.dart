import 'package:flutter/material.dart';
import 'app_string.dart';

class GpaCalculatorScreen extends StatefulWidget {
  const GpaCalculatorScreen({super.key});

  @override
  State<GpaCalculatorScreen> createState() => _GpaCalculatorScreenState();
}

class _GpaCalculatorScreenState extends State<GpaCalculatorScreen> {
  final _lastGpaController = TextEditingController(text: '0.00');
  final _lastHoursController = TextEditingController(text: '0');

  late Map<String, double> ujGradeMap;
  List<SubjectData> subjects = [];

  @override
  void initState() {
    super.initState();
    // Initialize with two empty subjects
    subjects = [
      SubjectData(index: 1, grade: ''),
      SubjectData(index: 2, grade: '')
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // University of Jordan Official Scale - Using translated keys
    ujGradeMap = {
      AppStrings.tr(context, 'a'): 4.00,
      AppStrings.tr(context, 'a_minus'): 3.75,
      AppStrings.tr(context, 'b_plus'): 3.50,
      AppStrings.tr(context, 'b'): 3.00,
      AppStrings.tr(context, 'b_minus'): 2.75,
      AppStrings.tr(context, 'c_plus'): 2.50,
      AppStrings.tr(context, 'c'): 2.00,
      AppStrings.tr(context, 'c_minus'): 1.75,
      AppStrings.tr(context, 'd_plus'): 1.50,
      AppStrings.tr(context, 'd'): 1.00,
      AppStrings.tr(context, 'd_minus'): 0.75,
      AppStrings.tr(context, 'f'): 0.00,
    };

    // Ensure default grade matches current translation
    for (var subject in subjects) {
      if (subject.grade.isEmpty) {
        subject.grade = AppStrings.tr(context, 'a');
      }
    }
  }

  // --- NUMBER FORMATTER HELPER ---
  String formatNumber(BuildContext context, dynamic value) {
    String input = value.toString();
    if (Localizations.localeOf(context).languageCode == 'ar') {
      const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
      const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
      for (int i = 0; i < english.length; i++) {
        input = input.replaceAll(english[i], arabic[i]);
      }
    }
    return input;
  }

  void _addSubject() {
    setState(() {
      subjects.add(SubjectData(
        index: subjects.length + 1, 
        grade: AppStrings.tr(context, 'a')
      ));
    });
  }

  void _reIndexSubjects() {
    for (int i = 0; i < subjects.length; i++) {
      subjects[i].index = i + 1;
    }
  }

  void _calculateGpa() {
    double previousTotalPoints = (double.tryParse(_lastGpaController.text) ?? 0) * (int.tryParse(_lastHoursController.text) ?? 0);
    int previousTotalHours = int.tryParse(_lastHoursController.text) ?? 0;

    double currentSemesterPoints = 0;
    int currentSemesterHours = 0;
    
    double cumulativePoints = previousTotalPoints;
    int cumulativeHours = previousTotalHours;

    for (var subject in subjects) {
      double gradeValue = ujGradeMap[subject.grade] ?? 0;
      int hours = subject.hours;

      currentSemesterPoints += (gradeValue * hours);
      currentSemesterHours += hours;

      if (subject.isRepeat && subject.oldGrade != null) {
        double oldGradeValue = ujGradeMap[subject.oldGrade!] ?? 0;
        cumulativePoints -= (oldGradeValue * hours); 
        cumulativePoints += (gradeValue * hours);
      } else {
        cumulativePoints += (gradeValue * hours);
        cumulativeHours += hours;
      }
    }

    double semesterGpa = currentSemesterHours > 0 ? (currentSemesterPoints / currentSemesterHours) : 0;
    double cumulativeGpa = cumulativeHours > 0 ? (cumulativePoints / cumulativeHours) : 0;

    _showResultDialog(semesterGpa, cumulativeGpa);
  }

  void _showResultDialog(double semester, double cumulative) {
    String rating = "";
    if (cumulative >= 3.65) rating = AppStrings.tr(context, 'excellent');
    else if (cumulative >= 3.00) rating = AppStrings.tr(context, 'very_good');
    else if (cumulative >= 2.50) rating = AppStrings.tr(context, 'good');
    else if (cumulative >= 2.00) rating = AppStrings.tr(context, 'satisfactory');
    else rating = AppStrings.tr(context, 'probation');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(AppStrings.tr(context, 'calc_results'), textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _resultRow(AppStrings.tr(context, 'semester_gpa'), semester.toStringAsFixed(2)),
            const Divider(thickness: 1),
            _resultRow(AppStrings.tr(context, 'cumulative_gpa'), cumulative.toStringAsFixed(2)),
            const SizedBox(height: 10),
            Text(rating, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: Text(AppStrings.tr(context, 'close'))
          ),
        ],
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label), 
          Text(
            formatNumber(context, value), 
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.tr(context, 'gpa_calc'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // --- PREVIOUS RECORDS SECTION ---
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(AppStrings.tr(context, 'prev_records'), style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _lastGpaController, 
                            keyboardType: const TextInputType.numberWithOptions(decimal: true), 
                            decoration: InputDecoration(
                              labelText: AppStrings.tr(context, 'prev_gpa'), 
                              border: const OutlineInputBorder()
                            )
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _lastHoursController, 
                            keyboardType: TextInputType.number, 
                            decoration: InputDecoration(
                              labelText: AppStrings.tr(context, 'passed_hours'), 
                              border: const OutlineInputBorder()
                            )
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20.0),
              child: Divider(thickness: 2, color: Colors.blueAccent),
            ),

            // --- SUBJECT CARDS SECTION ---
            ...subjects.asMap().entries.map((entry) {
              int idx = entry.key;
              SubjectData s = entry.value;

              return Column(
                children: [
                  SubjectCardWidget(
                    key: ValueKey(s.hashCode),
                    data: s, 
                    gradeMap: ujGradeMap,
                    onDelete: () {
                      if(subjects.length > 1) {
                        setState(() {
                          subjects.remove(s);
                          _reIndexSubjects();
                        });
                      }
                    },
                  ),
                  if (idx < subjects.length - 1)
                    const Divider(indent: 20, endIndent: 20, color: Colors.black12),
                ],
              );
            }),
            
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _addSubject, 
                    icon: const Icon(Icons.add), 
                    label: Text(AppStrings.tr(context, 'add_course')),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      side: const BorderSide(color: Colors.blueAccent),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _calculateGpa, 
                    icon: const Icon(Icons.calculate), 
                    label: Text(AppStrings.tr(context, 'calculate')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent, 
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      elevation: 2,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class SubjectData {
  int index;
  late String grade;
  int hours = 3;
  bool isRepeat = false;
  String? oldGrade;
  SubjectData({required this.index, required this.grade});
}

class SubjectCardWidget extends StatefulWidget {
  final SubjectData data;
  final Map<String, double> gradeMap;
  final VoidCallback onDelete;

  const SubjectCardWidget({super.key, required this.data, required this.gradeMap, required this.onDelete});

  @override
  State<SubjectCardWidget> createState() => _SubjectCardWidgetState();
}

class _SubjectCardWidgetState extends State<SubjectCardWidget> {
  
  // Local helper to format digits based on locale
  String _localFormat(BuildContext context, dynamic value) {
    String input = value.toString();
    if (Localizations.localeOf(context).languageCode == 'ar') {
      const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
      const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
      for (int i = 0; i < english.length; i++) {
        input = input.replaceAll(english[i], arabic[i]);
      }
    }
    return input;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${AppStrings.tr(context, 'course')} #${_localFormat(context, widget.data.index)}", 
                  style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)
                ),
                IconButton(onPressed: widget.onDelete, icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20)),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: widget.data.grade,
                    decoration: InputDecoration(labelText: AppStrings.tr(context, 'grade')),
                    items: widget.gradeMap.keys.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                    onChanged: (v) => setState(() => widget.data.grade = v!),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: widget.data.hours,
                    decoration: InputDecoration(labelText: AppStrings.tr(context, 'hours')),
                    items: [1, 2, 3, 4, 6].map((h) => DropdownMenuItem(
                      value: h, 
                      child: Text(_localFormat(context, h))
                    )).toList(),
                    onChanged: (v) => setState(() => widget.data.hours = v!),
                  ),
                ),
              ],
            ),
            CheckboxListTile(
              title: Text(AppStrings.tr(context, 'repeat_course'), style: const TextStyle(fontSize: 14)),
              value: widget.data.isRepeat,
              onChanged: (v) => setState(() => widget.data.isRepeat = v!),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            if (widget.data.isRepeat)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: DropdownButtonFormField<String>(
                  value: widget.data.oldGrade,
                  decoration: InputDecoration(
                    labelText: AppStrings.tr(context, 'old_grade'), 
                    border: const OutlineInputBorder()
                  ),
                  items: widget.gradeMap.keys.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                  onChanged: (v) => setState(() => widget.data.oldGrade = v),
                ),
              ),
          ],
        ),
      ),
    );
  }
}