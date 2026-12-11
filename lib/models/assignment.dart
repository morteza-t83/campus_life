enum AssignmentStatus { notStarted, inProgress, extended, overdue, completed }

class DeadlineExtension {
  const DeadlineExtension(this.deadline, {this.reason});

  final DateTime deadline;
  final String? reason;

  Map<String, Object?> toJson() => {
    'deadline': deadline.toUtc().toIso8601String(),
    'reason': reason,
  };

  factory DeadlineExtension.fromJson(Map<String, dynamic> json) =>
      DeadlineExtension(
        DateTime.parse(json['deadline'] as String),
        reason: json['reason'] as String?,
      );
}

class AssignmentItem {
  const AssignmentItem({
    required this.id,
    required this.title,
    this.checked = false,
  });

  final String id;
  final String title;
  final bool checked;

  AssignmentItem copyWith({bool? checked}) =>
      AssignmentItem(id: id, title: title, checked: checked ?? this.checked);

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'checked': checked,
  };

  factory AssignmentItem.fromJson(Map<String, dynamic> json) => AssignmentItem(
    id: json['id'] as String,
    title: json['title'] as String,
    checked: json['checked'] as bool,
  );
}

class Assignment {
  Assignment({
    required this.id,
    required this.courseId,
    required String title,
    required this.description,
    required this.createdAt,
    required this.deadline,
    required this.questionCount,
    required List<AssignmentItem> items,
    this.isCompleted = false,
    List<DeadlineExtension> extensions = const [],
  }) : title = title.trim(),
       items = List.unmodifiable(items),
       extensions = List.unmodifiable(extensions) {
    if (id.isEmpty ||
        courseId.isEmpty ||
        this.title.isEmpty ||
        questionCount < 0 ||
        items.any((item) => item.id.isEmpty || item.title.trim().isEmpty) ||
        items.map((item) => item.id).toSet().length != items.length) {
      throw ArgumentError('Invalid Assignment');
    }
  }

  final String id;
  final String courseId;
  final String title;
  final String description;
  final DateTime createdAt;
  final DateTime deadline;
  final int questionCount;
  final List<AssignmentItem> items;
  final bool isCompleted;
  final List<DeadlineExtension> extensions;

  DateTime get effectiveDeadline =>
      extensions.isEmpty ? deadline : extensions.last.deadline;

  Duration extensionDurationAt(int index) {
    final previous = index == 0 ? deadline : extensions[index - 1].deadline;
    return extensions[index].deadline.difference(previous);
  }

  Assignment extendDeadline(DateTime value, {String? reason}) {
    if (!value.isAfter(effectiveDeadline)) {
      throw ArgumentError.value(
        value,
        'value',
        'Must follow the current deadline',
      );
    }
    final explanation = reason?.trim();
    return copyWith(
      extensions: [
        ...extensions,
        DeadlineExtension(
          value,
          reason: explanation == '' ? null : explanation,
        ),
      ],
    );
  }

  double get progress =>
      items.isEmpty ? 0 : items.where((i) => i.checked).length / items.length;

  AssignmentStatus statusAt(DateTime now) {
    if (isCompleted) return AssignmentStatus.completed;
    if (now.isAfter(effectiveDeadline)) return AssignmentStatus.overdue;
    if (extensions.isNotEmpty) return AssignmentStatus.extended;
    if (items.any((item) => item.checked)) return AssignmentStatus.inProgress;
    return AssignmentStatus.notStarted;
  }

  Assignment copyWith({
    List<AssignmentItem>? items,
    bool? isCompleted,
    List<DeadlineExtension>? extensions,
  }) => Assignment(
    id: id,
    courseId: courseId,
    title: title,
    description: description,
    createdAt: createdAt,
    deadline: deadline,
    questionCount: questionCount,
    items: items ?? this.items,
    isCompleted: isCompleted ?? this.isCompleted,
    extensions: extensions ?? this.extensions,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'courseId': courseId,
    'title': title,
    'description': description,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'deadline': deadline.toUtc().toIso8601String(),
    'questionCount': questionCount,
    'items': items.map((item) => item.toJson()).toList(),
    'isCompleted': isCompleted,
    'extensions': extensions.map((extension) => extension.toJson()).toList(),
  };

  factory Assignment.fromJson(Map<String, dynamic> json) => Assignment(
    id: json['id'] as String,
    courseId: json['courseId'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    deadline: DateTime.parse(json['deadline'] as String),
    questionCount: json['questionCount'] as int,
    items: (json['items'] as List)
        .map((item) => AssignmentItem.fromJson(item as Map<String, dynamic>))
        .toList(),
    isCompleted: json['isCompleted'] as bool,
    extensions: (json['extensions'] as List? ?? const [])
        .map(
          (entry) => DeadlineExtension.fromJson(entry as Map<String, dynamic>),
        )
        .toList(),
  );
}
