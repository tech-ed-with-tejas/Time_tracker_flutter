import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:time_tracker/models/project_module.dart';
import 'package:time_tracker/provider/time_entry_provider.dart';

class AddTimeEntryScreen extends StatefulWidget {
  @override
  _AddTimeEntryScreenState createState() => _AddTimeEntryScreenState();
}

class _AddTimeEntryScreenState extends State<AddTimeEntryScreen> {
  double totalTime = 0.0;
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  String? _selectedTask;
  String? _selectedProject;

  @override
  void initState() {
    super.initState();
    _dateController.text = _selectedDate.toString().split(' ')[0];
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = picked.toString().split(' ')[0];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TimeEntryProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text('Add Time Entry'),backgroundColor: Theme.of(context).colorScheme.inversePrimary,),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // PROJECT DROPDOWN
              Align(
                alignment: Alignment.centerLeft,
                child: Text("Project", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              _buildInputContainer(
                child: DropdownButton<String>(
                  value: _selectedProject,
                  isExpanded: true,
                  hint: Text("Select Project"),
                  items: provider.project.map((project) {
                    return DropdownMenuItem(
                      value: project.id,
                      child: Text(project.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedProject = value;
                      _selectedTask = null; // reset task when project changes
                    });
                  },
                ),
              ),
              SizedBox(height: 20),

              // TASK DROPDOWN
              Align(
                alignment: Alignment.centerLeft,
                child: Text("Task", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              _buildInputContainer(
                child: DropdownButton<String>(
                  value: _selectedTask,
                  isExpanded: true,
                  hint: Text("Select Task"),
                  items: provider.task.map((task) {
                    return DropdownMenuItem(
                      value: task.id,
                      child: Text(task.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedTask = value);
                  },
                ),
              ),
              SizedBox(height: 20),

              // TIME INPUT
              Align(
                alignment: Alignment.centerLeft,
                child: Text("Time (hours)", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              _buildInputContainer(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(border: InputBorder.none, hintText: "e.g. 2.5"),
                  onChanged: (value) {
                    totalTime = double.tryParse(value) ?? 0.0;
                  },
                ),
              ),
              SizedBox(height: 20),

              // DATE PICKER
              Align(
                alignment: Alignment.centerLeft,
                child: Text("Date", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              _buildInputContainer(
                child: TextField(
                  controller: _dateController,
                  readOnly: true,
                  decoration: InputDecoration(
                      border: InputBorder.none,
                      suffixIcon: Icon(Icons.calendar_today)
                  ),
                  onTap: () => _selectDate(context),
                ),
              ),
              SizedBox(height: 20),

              // NOTES
              Align(
                alignment: Alignment.centerLeft,
                child: Text("Notes", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              _buildInputContainer(
                child: TextField(
                  controller: _noteController,
                  maxLines: 3,
                  decoration: InputDecoration(border: InputBorder.none, hintText: "Optional notes"),
                ),
              ),
              SizedBox(height: 30),

              ElevatedButton(
                onPressed: () => _saveTimeEntry(context),
                child: Text("Save Entry"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: child,
    );
  }

  // ✅ SAVE ENTRY
  void _saveTimeEntry(BuildContext context) {
    final provider = Provider.of<TimeEntryProvider>(context, listen: false);

    if (_selectedProject == null || _selectedTask == null || totalTime == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    final timeEntry = TimeEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      projectId: _selectedProject!,
      taskId: _selectedTask!,
      totalTime: totalTime,
      notes: _noteController.text,
      date: _selectedDate,
    );

    provider.addTimer(timeEntry);
    Navigator.pop(context);
  }
}