import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:time_tracker/models/project_module.dart';
import 'package:localstorage/localstorage.dart';

class TimeEntryProvider with ChangeNotifier {
  final LocalStorage storage;
  List<TimeEntry> _entries = [];
  List<Project> _project = [];
  List<Task> _task = [];

  TimeEntryProvider(this.storage);

  List<TimeEntry> get entries => _entries;
  List<Task> get task => _task;
  List<Project> get project => _project;

  Future<void> init() async {
    await _loadTimeEntryFromStorage();
    await _loadTaskFromStorage();
    await _loadProjectStorage();
  }

   Future<void> _loadProjectStorage() async {
    final items = storage.getItem('project');
    if (items != null) {
      _project = (items as List)
          .map((item) => Project.fromJson(item))
          .toList();
    }
    notifyListeners();
  }

  Future<void> _loadTaskFromStorage() async {
    final items = storage.getItem('task');
    if (items != null) {
      _task = (items as List)
          .map((item) => Task.fromJson(item))
          .toList();
    }
    notifyListeners();
  }
  Future<void> _loadTimeEntryFromStorage() async {
    final items = storage.getItem('timeEntry');
    if (items != null) {
      _entries = (items as List)
          .map((item) => TimeEntry.fromJson(item))
          .toList();
    }
    notifyListeners();
  }

   Future<void> _saveTimeEntryToStorage() async {
    storage.setItem(
      'timeEntry',
      jsonEncode(_entries.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _saveProducttoStorage() async {
    storage.setItem(
      'project',
      jsonEncode(_project.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _saveTasktoStorage() async {
    storage.setItem(
      'task',
      jsonEncode(_task.map((e) => e.toJson()).toList()),
    );
  }

  void addTask(Task task) {
    _task.add(task);
    _saveTasktoStorage();
    notifyListeners();
  }
  void addproject(Project project) {
    _project.add(project);
    _saveProducttoStorage();
    notifyListeners();
  }
  void addTimer(TimeEntry timerdata) {
    _entries.add(timerdata);
    _saveTimeEntryToStorage();
    notifyListeners();
  }

  Project? getProjectById(String id) {
    try {
      return _project.firstWhere((project) => project.id == id);
    } catch (e) {
      return null;
    }
  }

  Task? getTaskById(String id) {
    try {
      return _task.firstWhere((project) => project.id == id);
    } catch (e) {
      return null;
    }
  }


  void addOrUpdateentries(TimeEntry expense) {
    int index = _entries.indexWhere((e) => e.id == expense.id);
    if (index != -1) {
      _entries[index] = expense;
    } else {
      _entries.add(expense);
    }
    _saveTimeEntryToStorage();
    notifyListeners();
  }

  void removeTimer(String id) {
    _entries.removeWhere((expense) => expense.id == id);
    _saveTimeEntryToStorage();
    notifyListeners();
  }
  void removeTask(String id) {
    _task.removeWhere((cat) => cat.id == id);
    _saveTasktoStorage();
    notifyListeners();
  }

  void removeproject(String id) {
    _project.removeWhere((t) => t.id == id);
    _saveProducttoStorage();
    notifyListeners();
  }
}