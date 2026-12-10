import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../models/semester.dart';
import '../models/event.dart';

class SemesterStore {
  SemesterStore._(this._file, this._data, this._semesters);

  final File _file;
  Map<String, dynamic> _data;
  List<Semester> _semesters;
  bool _saving = false;

  static Future<SemesterStore> open(File file) async {
    final Map<String, dynamic> data;
    if (await file.exists()) {
      data = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      if (data['version'] != 1 || data['settings'] is! Map<String, dynamic>) {
        throw const FormatException('Unsupported local data');
      }
    } else {
      data = {
        'version': 1,
        'settings': {'locale': 'fa', 'theme': 'system'},
        'semesters': <dynamic>[],
      };
    }
    final semesters = (data['semesters'] as List)
        .map((value) => Semester.fromJson(value as Map<String, dynamic>))
        .toList();
    if (semesters.where((s) => !s.isArchived).length > 1 ||
        semesters.map((s) => s.id).toSet().length != semesters.length) {
      throw const FormatException('Inconsistent Semesters');
    }
    final events = ((data['events'] as List?) ?? [])
        .map((value) => Event.fromJson(value as Map<String, dynamic>))
        .toList();
    if (events.map((event) => event.id).toSet().length != events.length) {
      throw const FormatException('Duplicate Events');
    }
    return SemesterStore._(file, data, List.unmodifiable(semesters));
  }

  List<Event> get events => List.unmodifiable(
    ((_data['events'] as List?) ?? []).map(
      (value) => Event.fromJson(value as Map<String, dynamic>),
    ),
  );

  Future<void> saveEvent(Event event) async {
    if (_saving) throw StateError('A save is already in progress');
    final updated = [...events];
    final index = updated.indexWhere((item) => item.id == event.id);
    if (index < 0) {
      updated.add(event);
    } else {
      updated[index] = event;
    }
    await _save({..._data, 'events': updated.map((e) => e.toJson()).toList()});
  }

  String newEventId() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  List<Semester> get semesters => _semesters;
  Map<String, dynamic> get settings =>
      Map.unmodifiable(_data['settings'] as Map<String, dynamic>);
  Semester? get activeSemester =>
      _semesters.where((s) => !s.isArchived).firstOrNull;

  Future<void> updatePreferences({
    String? locale,
    String? theme,
    int? weekStart,
  }) async {
    if (locale != null && !['fa', 'en'].contains(locale) ||
        theme != null && !['light', 'dark', 'system'].contains(theme) ||
        weekStart != null && (weekStart < 1 || weekStart > 7)) {
      throw ArgumentError('Invalid appearance preference');
    }
    if (_saving) throw StateError('A save is already in progress');
    final data = {
      ..._data,
      'settings': {
        ...settings,
        'locale': ?locale,
        'theme': ?theme,
        'weekStart': ?weekStart,
      },
    };
    await _save(data);
  }

  Future<void> _save(Map<String, dynamic> data) async {
    _saving = true;
    try {
      await _file.parent.create(recursive: true);
      final pending = File('${_file.path}.pending');
      await pending.writeAsString(jsonEncode(data), flush: true);
      await pending.rename(_file.path);
      _data = data;
    } finally {
      _saving = false;
    }
  }

  Future<Semester> createSemester({
    required String title,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (_saving || activeSemester != null) {
      throw StateError('Only one active Semester is allowed');
    }
    final random = Random.secure();
    final semester = Semester(
      id: List.generate(
        16,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join(),
      title: title,
      startDate: startDate,
      endDate: endDate,
      createdAt: DateTime.now().toUtc(),
    );
    final updated = [..._semesters, semester];
    final data = {
      ..._data,
      'semesters': updated.map((s) => s.toJson()).toList(),
    };
    await _save(data);
    _semesters = List.unmodifiable(updated);
    return semester;
  }
}
