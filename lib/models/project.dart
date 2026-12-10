class ProjectTask {
  ProjectTask({required this.id, required String title, this.isChecked = false})
    : title = title.trim() {
    if (id.isEmpty || this.title.isEmpty) throw ArgumentError('Invalid task');
  }

  final String id;
  final String title;
  final bool isChecked;

  ProjectTask copyWith({String? title, bool? isChecked}) => ProjectTask(
    id: id,
    title: title ?? this.title,
    isChecked: isChecked ?? this.isChecked,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'isChecked': isChecked,
  };

  factory ProjectTask.fromJson(Map<String, dynamic> json) => ProjectTask(
    id: json['id'] as String,
    title: json['title'] as String,
    isChecked: json['isChecked'] as bool,
  );
}

class ProjectPhase {
  ProjectPhase({
    required this.id,
    required String title,
    String description = '',
    required this.deadline,
    required List<ProjectTask> tasks,
    this.isCompleted = false,
  }) : title = title.trim(),
       description = description.trim(),
       tasks = List.unmodifiable(tasks) {
    if (id.isEmpty ||
        this.title.isEmpty ||
        tasks.map((task) => task.id).toSet().length != tasks.length) {
      throw ArgumentError('Invalid Project Phase');
    }
  }

  final String id;
  final String title;
  final String description;
  final DateTime deadline;
  final List<ProjectTask> tasks;
  final bool isCompleted;

  int get checkedCount => tasks.where((task) => task.isChecked).length;
  double get progress => tasks.isEmpty ? 0 : checkedCount / tasks.length;

  ProjectPhase copyWith({
    String? title,
    String? description,
    DateTime? deadline,
    List<ProjectTask>? tasks,
    bool? isCompleted,
  }) => ProjectPhase(
    id: id,
    title: title ?? this.title,
    description: description ?? this.description,
    deadline: deadline ?? this.deadline,
    tasks: tasks ?? this.tasks,
    isCompleted: isCompleted ?? this.isCompleted,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'deadline': deadline.toUtc().toIso8601String(),
    'tasks': tasks.map((task) => task.toJson()).toList(),
    'isCompleted': isCompleted,
  };

  factory ProjectPhase.fromJson(Map<String, dynamic> json) => ProjectPhase(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    deadline: DateTime.parse(json['deadline'] as String),
    tasks: (json['tasks'] as List)
        .map((value) => ProjectTask.fromJson(value as Map<String, dynamic>))
        .toList(),
    isCompleted: json['isCompleted'] as bool? ?? false,
  );
}

class Project {
  Project({
    required this.id,
    required this.courseId,
    required String title,
    String description = '',
    required List<ProjectPhase> phases,
    required this.createdAt,
  }) : title = title.trim(),
       description = description.trim(),
       phases = List.unmodifiable(phases) {
    if (id.isEmpty ||
        courseId.isEmpty ||
        this.title.isEmpty ||
        phases.map((phase) => phase.id).toSet().length != phases.length) {
      throw ArgumentError('Invalid Project');
    }
  }

  final String id;
  final String courseId;
  final String title;
  final String description;
  final List<ProjectPhase> phases;
  final DateTime createdAt;

  int get taskCount => phases.fold(0, (sum, phase) => sum + phase.tasks.length);
  int get checkedCount =>
      phases.fold(0, (sum, phase) => sum + phase.checkedCount);
  double get progress => taskCount == 0 ? 0 : checkedCount / taskCount;

  Project copyWith({
    String? title,
    String? description,
    List<ProjectPhase>? phases,
  }) => Project(
    id: id,
    courseId: courseId,
    title: title ?? this.title,
    description: description ?? this.description,
    phases: phases ?? this.phases,
    createdAt: createdAt,
  );

  Project withPhase(ProjectPhase phase) => copyWith(
    phases: [
      for (final existing in phases)
        if (existing.id == phase.id) phase else existing,
      if (!phases.any((existing) => existing.id == phase.id)) phase,
    ],
  );

  Map<String, Object> toJson() => {
    'id': id,
    'courseId': courseId,
    'title': title,
    'description': description,
    'phases': phases.map((phase) => phase.toJson()).toList(),
    'createdAt': createdAt.toUtc().toIso8601String(),
  };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
    id: json['id'] as String,
    courseId: json['courseId'] as String,
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    phases: (json['phases'] as List)
        .map((value) => ProjectPhase.fromJson(value as Map<String, dynamic>))
        .toList(),
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
