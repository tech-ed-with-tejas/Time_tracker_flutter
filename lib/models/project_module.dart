class Project {
  final String id;
  final String name;

  Project({required this.id, required this.name});
  factory Project.fromJson(Map<String,dynamic> json){
    return Project(
      id: json['id'],
      name: json['name'],
    );
  }

  Map<String,dynamic> toJson(){
    return{
      'id': id,
      'name': name,
    };
  }
}

class Task {
  final String id;
  final String name;

  Task({required this.id, required this.name});

  factory Task.fromJson(Map<String,dynamic> json){
    return Task(
      id: json['id'],
      name: json['name'],
    );
  }

  Map<String,dynamic> toJson(){
    return{
      'id': id,
      'name': name,
    };
  }
}

class TimeEntry {
  final String id;
  final String projectId;
  final String taskId;
  final double totalTime;
  final DateTime date;
  final String notes;

  TimeEntry({
    required this.id,
    required this.projectId,
    required this.taskId,
    required this.totalTime,
    required this.date,
    required this.notes,
  });

  factory TimeEntry.fromJson(Map<String, dynamic> json) {
    return TimeEntry(
      id: json['id'],
      projectId: json['projectId'],
      taskId: json['taskId'],
      notes: json['note'],
      date: DateTime.parse(json['date']),
      totalTime: json['totalTime'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'projectId': projectId,
      'taskId': taskId,
      'notes': notes,
      'totalTime': totalTime,
      "date": date.toString(),
    };
  }
}