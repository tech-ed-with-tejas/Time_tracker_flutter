
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:time_tracker/models/project_module.dart';
import 'package:time_tracker/provider/time_entry_provider.dart';

class TaskManagementScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Manage Task'),backgroundColor: Theme.of(context).colorScheme.inversePrimary,),
      body: Consumer<TimeEntryProvider>(
        builder: (context, provider, child) {
          return ListView.builder(
            itemCount: provider.task.length,
            itemBuilder: (context, index) {
              final tag = provider.task[index];
              return ListTile(
                title: Text(tag.name),
                trailing: IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () {
                    provider.removeTask(tag.id);
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddTagDialog(context);
        },
        child: Icon(Icons.add),
        tooltip: 'Add Task',
      ),
    );
  }

  void _showAddTagDialog(BuildContext context) {
    final TextEditingController _tagNameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add Task'),
          content: TextField(
            controller: _tagNameController,
            decoration: InputDecoration(labelText: 'Task Name'),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final tag = Task(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: _tagNameController.text,
                );
                Provider.of<TimeEntryProvider>(
                  context,
                  listen: false,
                ).addTask(tag);
                Navigator.pop(context);
              },
              child: Text('Add'),
            ),
          ],
        );
      },
    );
  }
}
