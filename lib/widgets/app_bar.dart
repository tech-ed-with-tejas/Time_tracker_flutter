
// import 'package:expense_tracker/widgets/category_management_screen.dart' show CategoryManagementScreen;
// import 'package:expense_tracker/widgets/tag_management_screen.dart';
import 'package:flutter/material.dart';
import 'package:time_tracker/widgets/project_management_screen.dart';
import 'package:time_tracker/widgets/task_management_screen.dart';



class MyDrawer extends StatelessWidget {
  const MyDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
                decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.inversePrimary, ),
                child: const Center(child: Text('Menu',style: TextStyle(fontSize: 20),)),
                ),
                ListTile(
                leading: const Icon(Icons.folder),
                title: const Text('Projects'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) =>  ProjectManagementScreen()),
                  );
                },
                ),
                ListTile(
                leading: const Icon(Icons.assignment_outlined),
                title: const Text('Task'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) =>  TaskManagementScreen()),);
                },
          ),
        ],
      ),
    );
  }
}
