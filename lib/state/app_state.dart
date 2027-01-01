import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/utils.dart';
import '../models/budget_entry.dart';
import '../models/note.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../services/storage_service.dart';

/// Holds ALL app data + business logic. Screens only read from it and call
/// its methods, so the UI files stay small.
class AppState extends ChangeNotifier {
  AppState(this._storage);

  final StorageService _storage;

  static const _kTasks = 'tasks_v2';
  static const _kProjects = 'projects_v2';
  static const _kNotes = 'notes_v2';
  static const _kBudgetEntries = 'budget_entries_v1';
  static const _kLegacyTasks = 'saved_tasks'; // from the first version
  static const _kUserName = 'user_name';
  static const _kDark = 'is_dark';
  static const _kBackgroundImage = 'background_image_path';
  static const _kLightForeground = 'light_foreground';

  List<Task> _tasks = [];
  List<Project> _projects = [];
  List<Note> _notes = [];
  List<BudgetEntry> _budgetEntries = [];
  String _userName = 'Harsha';
  bool _isDark = true;
  String? _backgroundImagePath;
  bool _isLightForeground = true;
  String? _selectedProjectId;

  // ---------------------------------------------------------------- getters
  List<Project> get projects => List.unmodifiable(_projects);
  List<Task> get allTasks => List.unmodifiable(_tasks);
  List<Note> get notes => List.unmodifiable(_notes);
  List<BudgetEntry> get budgetEntries => List.unmodifiable(_budgetEntries);
  String get userName => _userName;
  bool get isDark => _isDark;
  String? get backgroundImagePath => _backgroundImagePath;
  bool get isLightForeground => _isLightForeground;
  String? get selectedProjectId => _selectedProjectId;

  Project? get selectedProject => projectById(_selectedProjectId ?? '');

  Project? projectById(String id) {
    for (final p in _projects) {
      if (p.id == id) return p;
    }
    return null;
  }

  int get activeCount => _tasks.where((t) => !t.isCompleted).length;
  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  int get overdueCount => _tasks.where((t) => t.isOverdue).length;

  int activeIn(String projectId) =>
      _tasks.where((t) => t.projectId == projectId && !t.isCompleted).length;
  int completedIn(String projectId) =>
      _tasks.where((t) => t.projectId == projectId && t.isCompleted).length;

  double progressOf(String projectId) {
    final total = activeIn(projectId) + completedIn(projectId);
    return total == 0 ? 0 : completedIn(projectId) / total;
  }

  /// Tasks shown in the To Do panel: filtered by project, unfinished first,
  /// then favourites, then earliest due date.
  List<Task> get visibleTasks {
    final order = {for (var i = 0; i < _tasks.length; i++) _tasks[i]: i};
    final list = _tasks
        .where((t) =>
            _selectedProjectId == null || t.projectId == _selectedProjectId)
        .toList();
    list.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
      if (a.dueDate != null && b.dueDate != null) {
        final c = a.dueDate!.compareTo(b.dueDate!);
        if (c != 0) return c;
      } else if (a.dueDate != null) {
        return -1;
      } else if (b.dueDate != null) {
        return 1;
      }
      return order[a]!.compareTo(order[b]!);
    });
    return list;
  }

  // ---------------------------------------------------------------- loading
  Future<void> load() async {
    await _storage.init();
    _userName = _storage.getString(_kUserName) ?? _userName;
    _isDark = _storage.getBool(_kDark) ?? _isDark;
    _backgroundImagePath = _storage.getString(_kBackgroundImage);
    _isLightForeground = _storage.getBool(_kLightForeground) ?? true;

    _projects =
        (_storage.readList(_kProjects) ?? []).map(Project.fromJson).toList();
    _notes = (_storage.readList(_kNotes) ?? []).map(Note.fromJson).toList();
    _budgetEntries = (_storage.readList(_kBudgetEntries) ?? [])
        .map(BudgetEntry.fromJson)
        .toList();

    final saved =
        _storage.readList(_kTasks) ?? _storage.readList(_kLegacyTasks);
    _tasks = (saved ?? []).map(Task.fromJson).toList();

    if (_projects.isEmpty) _projects.add(_defaultProject());

    // Old tasks (or tasks of a deleted project) go to the first project.
    for (final t in _tasks) {
      if (projectById(t.projectId) == null) t.projectId = _projects.first.id;
    }
    _saveProjects();
    _saveTasks();
  }

  Project _defaultProject() => Project(
        id: newId(),
        name: 'General',
        description: 'Tasks that do not belong to a project',
        colorValue: AppColors.cardPalette[0].toARGB32(),
      );

  // ------------------------------------------------------------------ tasks
  void addTask(String title, {required String projectId, DateTime? dueDate}) {
    final text = title.trim();
    if (text.isEmpty) return;
    _tasks.add(Task(
      id: newId(),
      title: text,
      projectId: projectId,
      dueDate: dueDate,
    ));
    _changed(tasks: true);
  }

  void toggleTask(String id) {
    final t = _tasks.firstWhere((t) => t.id == id);
    t.isCompleted = !t.isCompleted;
    _changed(tasks: true);
  }

  void updateTask(
    String id, {
    required String title,
    required String projectId,
    required DateTime? dueDate,
  }) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty || projectById(projectId) == null) return;
    final task = _tasks.firstWhere((task) => task.id == id);
    task.title = cleanTitle;
    task.projectId = projectId;
    task.dueDate = dueDate;
    _changed(tasks: true);
  }

  void toggleFavorite(String id) {
    final t = _tasks.firstWhere((t) => t.id == id);
    t.isFavorite = !t.isFavorite;
    _changed(tasks: true);
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    _changed(tasks: true);
  }

  void clearCompleted() {
    _tasks.removeWhere((t) => t.isCompleted);
    _changed(tasks: true);
  }

  // --------------------------------------------------------------- projects
  void addProject(String name, String description) {
    final text = name.trim();
    if (text.isEmpty) return;
    final color =
        AppColors.cardPalette[_projects.length % AppColors.cardPalette.length]
            .toARGB32();
    _projects.add(Project(
      id: newId(),
      name: text,
      description: description.trim(),
      colorValue: color,
    ));
    _changed(projects: true);
  }
  void setProjectColor(String id, int colorValue) {
    final p = projectById(id);
    if (p == null) return;
    p.colorValue = colorValue;
    _changed(projects: true);
  }
  /// The last remaining project cannot be deleted (tasks need a home).
  void deleteProject(String id) {
    if (_projects.length <= 1) return;
    _projects.removeWhere((p) => p.id == id);
    _tasks.removeWhere((t) => t.projectId == id);
    if (_selectedProjectId == id) _selectedProjectId = null;
    _changed(projects: true, tasks: true);
  }

  /// Tap a project to filter the To Do list, tap again to clear the filter.
  void selectProject(String? id) {
    _selectedProjectId = _selectedProjectId == id ? null : id;
    notifyListeners();
  }

  // ------------------------------------------------------------------ notes
  void addNote(String title, String body) {
    final color =
        AppColors.cardPalette[_notes.length % AppColors.cardPalette.length]
            .toARGB32();
    _notes.insert(
      0,
      Note(
        id: newId(),
        title: title,
        body: body,
        colorValue: color,
        createdAt: DateTime.now(),
      ),
    );
    _changed(notes: true);
  }

  void updateNote(String id, String title, String body) {
    final n = _notes.firstWhere((n) => n.id == id);
    n.title = title;
    n.body = body;
    _changed(notes: true);
  }

  void deleteNote(String id) {
    _notes.removeWhere((n) => n.id == id);
    _changed(notes: true);
  }

  // --------------------------------------------------------- budget planner
  List<BudgetEntry> budgetEntriesForMonth(DateTime month) {
    final entries = _budgetEntries
        .where((entry) =>
            entry.date.year == month.year && entry.date.month == month.month)
        .toList();
    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  void addBudgetEntry({
    required String title,
    required String category,
    required double amount,
    required DateTime date,
    required bool isIncome,
  }) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty || amount <= 0) return;
    _budgetEntries.add(BudgetEntry(
      id: newId(),
      title: cleanTitle,
      category: category,
      amount: amount,
      date: date,
      isIncome: isIncome,
    ));
    _saveBudgetEntries();
    notifyListeners();
  }

  void deleteBudgetEntry(String id) {
    _budgetEntries.removeWhere((entry) => entry.id == id);
    _saveBudgetEntries();
    notifyListeners();
  }

  // --------------------------------------------------------------- settings
  void setUserName(String name) {
    final text = name.trim();
    if (text.isEmpty) return;
    _userName = text;
    _storage.setString(_kUserName, text);
    notifyListeners();
  }

  void toggleTheme() {
    _isDark = !_isDark;
    _storage.setBool(_kDark, _isDark);
    notifyListeners();
  }

  void toggleForegroundColor() {
    _isLightForeground = !_isLightForeground;
    _storage.setBool(_kLightForeground, _isLightForeground);
    notifyListeners();
  }

  void setBackgroundImagePath(String? path) {
    final value = path?.trim();
    _backgroundImagePath = value == null || value.isEmpty ? null : value;
    if (_backgroundImagePath == null) {
      _storage.remove(_kBackgroundImage);
    } else {
      _storage.setString(_kBackgroundImage, _backgroundImagePath!);
    }
    notifyListeners();
  }

  void resetAll() {
    _tasks = [];
    _notes = [];
    _projects = [_defaultProject()];
    _selectedProjectId = null;
    _changed(tasks: true, projects: true, notes: true);
  }

  // ------------------------------------------------------------ persistence
  void _changed({bool tasks = false, bool projects = false, bool notes = false}) {
    if (tasks) _saveTasks();
    if (projects) _saveProjects();
    if (notes) _saveNotes();
    notifyListeners();
  }

  void _saveTasks() =>
      _storage.writeList(_kTasks, _tasks.map((e) => e.toJson()).toList());
  void _saveProjects() =>
      _storage.writeList(_kProjects, _projects.map((e) => e.toJson()).toList());
  void _saveNotes() =>
      _storage.writeList(_kNotes, _notes.map((e) => e.toJson()).toList());
  void _saveBudgetEntries() => _storage.writeList(
        _kBudgetEntries,
        _budgetEntries.map((entry) => entry.toJson()).toList(),
      );
}
