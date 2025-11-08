import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:time_tracker/models/project_module.dart';
import 'package:time_tracker/provider/time_entry_provider.dart';
import 'package:time_tracker/widgets/app_bar.dart';
import 'package:time_tracker/widgets/time_entry_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}


class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }


  Widget build(BuildContext context) {
    final timeProvider = Provider.of<TimeEntryProvider>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Time Tracking'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All Events'),
            Tab(text: 'Grouped By Projects'),
          ],
        ),
      ),
      drawer: const MyDrawer(),
       body: TabBarView(
        controller: _tabController,
        children: [
          // --- Tab 1: By Date ---
          _buildAllEventsList(timeProvider),

          // --- Tab 2: By Category (grouped view placeholder) ---
          _buildGroupedProjectTaskList(timeProvider),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to the screen to add a new time entry
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddTimeEntryScreen()),
          );
        },
        child: Icon(Icons.add),
        tooltip: 'Add Time Entry',
      ),
    );
  }

  // 🧾 List of expenses by date
  Widget _buildAllEventsList(TimeEntryProvider provider) {
    final entries = provider.entries;
    // final projects = provider.project;
    // final task = provider.task;


    if (entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
        Icon(
          Icons.hourglass_empty,
          size: 48,
          color: Colors.grey,
        ),
        SizedBox(height: 16),
        Text(
          'No time entries yet!',
          style: TextStyle(color: Colors.grey, fontSize: 18,fontWeight:FontWeight.bold),
        ),
        Text(
          'Tap the + button to add your first entry.',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final expense = entries[index];
        final projectName = provider.getProjectById(expense.projectId)?.name;
        final taskName = provider.getTaskById(expense.taskId)?.name;
        print(taskName);
        print(projectName);
        return Card(
  color: Colors.white,
  elevation: 2,
  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  ),
  child: Padding(
    padding: const EdgeInsets.all(16.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // LEFT SIDE CONTENT
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TITLE
              Text(
                '$projectName - $taskName',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.teal,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                'Total Time: ${expense.totalTime} hours',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
              ),

              Text(
                'Date: ${_formatDate(expense.date)}',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
              ),

              const SizedBox(height: 4),
              Text(
                'Note: ${expense.notes}',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),

        // DELETE BUTTON
        IconButton(
          icon: const Icon(Icons.delete, color: Colors.red, size: 22),
          onPressed: () {
            provider.removeTimer(expense.id);
          },
        ),
      ],
    ),
  ),
);
      },
    );
  }
   String _formatDate(DateTime date) {
    return "${_monthName(date.month)} ${date.day}, ${date.year}";
  }
  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  Widget _buildGroupedProjectTaskList(TimeEntryProvider provider) {
  final entries = provider.entries;

  // Group entries by projectId → taskId
  final Map<String, Map<String, List<TimeEntry>>> grouped = {};

  for (var e in entries) {
    grouped.putIfAbsent(e.projectId, () => {});
    grouped[e.projectId]!.putIfAbsent(e.taskId, () => []);
    grouped[e.projectId]![e.taskId]!.add(e);
  }

  if (entries.isEmpty) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.hourglass_empty, size: 48, color: Colors.grey),
          SizedBox(height: 12),
          Text("No time entries yet!",
              style: TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }

  return ListView(
    padding: const EdgeInsets.all(12),
    children: grouped.entries.map((projectEntry) {
      final projectId = projectEntry.key;
      final taskMap = projectEntry.value;

      final projectName =
          provider.getProjectById(projectId)?.name ?? "Unknown Project";

      return Card(
        elevation: 2,
        margin: const EdgeInsets.only(bottom: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // PROJECT TITLE
              Text(
                projectName,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal[700]),
              ),
              SizedBox(height: 10),

              // TASK LIST
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: taskMap.entries.map((taskEntry) {
                  final taskId = taskEntry.key;
                  final taskEntries = taskEntry.value;

                  final taskName =
                      provider.getTaskById(taskId)?.name ?? "Unknown Task";

                  // total hours for this task
                  final totalHours = taskEntries.fold<double>(
                      0, (sum, e) => sum + e.totalTime);

                  // first entry's date OR latest date
                  final date = taskEntries.first.date;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      " - $taskName: ${totalHours.toStringAsFixed(0)} hours (${_formatDate(date)})",
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey[800],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      );
    }).toList(),
  );


}
}