import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  WindowOptions windowOptions = const WindowOptions(
    size: Size(400, 800),
    minimumSize: Size(350, 600),
    maximumSize: Size(500, 900),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    // මෙතැන hidden කිරීමෙන් Windows හි default title bar එක ඉවත් වේ
    titleBarStyle: TitleBarStyle.hidden, 
  );

  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(const TodoApp());
}

class Task {
  String title;
  bool isCompleted;
  bool isFavorite;

  Task({required this.title, this.isCompleted = false, this.isFavorite = false});

  Map<String, dynamic> toJson() => {
        'title': title,
        'isCompleted': isCompleted,
        'isFavorite': isFavorite,
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        title: json['title'],
        isCompleted: json['isCompleted'],
        isFavorite: json['isFavorite'],
      );
}

class TodoApp extends StatefulWidget {
  const TodoApp({super.key});

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  bool _isDarkMode = true; // Default Dark mode

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'To Do List',
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F7FC),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      home: TodoHomeScreen(
        isDarkMode: _isDarkMode,
        onThemeToggle: _toggleTheme,
      ),
    );
  }
}

class TodoHomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onThemeToggle;

  const TodoHomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
  });

  @override
  State<TodoHomeScreen> createState() => _TodoHomeScreenState();
}

class _TodoHomeScreenState extends State<TodoHomeScreen> {
  final TextEditingController _controller = TextEditingController();
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tasksString = prefs.getString('saved_tasks');
    if (tasksString != null) {
      List<dynamic> decodedData = jsonDecode(tasksString);
      setState(() {
        _tasks = decodedData.map((item) => Task.fromJson(item)).toList();
      });
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    String encodedData = jsonEncode(_tasks.map((task) => task.toJson()).toList());
    await prefs.setString('saved_tasks', encodedData);
  }

  void _addTask() {
    if (_controller.text.trim().isNotEmpty) {
      setState(() {
        _tasks.add(Task(title: _controller.text.trim()));
        _controller.clear();
      });
      _saveTasks();
    }
  }

  void _toggleTaskCompletion(int index) {
    setState(() {
      _tasks[index].isCompleted = !_tasks[index].isCompleted;
    });
    _saveTasks();
  }

  void _toggleFavorite(int index) {
    setState(() {
      _tasks[index].isFavorite = !_tasks[index].isFavorite;
    });
    _saveTasks();
  }

  void _deleteTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
    _saveTasks();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkMode;

    int completedCount = _tasks.where((t) => t.isCompleted).length;
    int totalCount = _tasks.length;

    return Scaffold(
      body: Column(
        children: [
          // මෙතැනින් අපේ Custom Window Title Bar එක සකසා ඇත (Minimize, Maximize, Close buttons සහ Dragging வசதிகள்)
          Container(
            height: 35,
            color: Colors.transparent,
            child: Row(
              children: [
                // Window එක Drag කර මූව් කිරීමට මෙම කොටස උදව් වේ
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onPanStart: (details) {
                      windowManager.startDragging();
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(left: 15, top: 10),
                      child: Text(
                        'Simple Do',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
                // Minimize Button
                // Minimize Button
                IconButton(
                  icon: Icon(Icons.remove, size: 14, color: isDark ? Colors.white70 : Colors.black54),
                  onPressed: () => windowManager.minimize(),
                  constraints: const BoxConstraints.tightFor(width: 35, height: 35),
                  padding: EdgeInsets.zero,
                ),
                // Maximize / Restore Button
                IconButton(
                  icon: Icon(Icons.crop_square, size: 13, color: isDark ? Colors.white70 : Colors.black54),
                  onPressed: () async {
                    if (await windowManager.isMaximized()) {
                      windowManager.unmaximize();
                    } else {
                      windowManager.maximize();
                    }
                  },
                  constraints: const BoxConstraints.tightFor(width: 35, height: 35),
                  padding: EdgeInsets.zero,
                ),
                // Close Button
                IconButton(
                  icon: Icon(Icons.close, size: 14, color: isDark ? Colors.white70 : Colors.black54),
                  onPressed: () => windowManager.close(),
                  constraints: const BoxConstraints.tightFor(width: 35, height: 35),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),

          // ඉතිරි ඇප් එකේ ප්‍රධාන කොටස
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 5),
                  
                  // 'My Tasks', Count සහ Dark/Light Toggle අයිකන් එක එකම පේළියක
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'My Tasks',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            '$completedCount / $totalCount completed',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            icon: Icon(
                              isDark ? Icons.light_mode : Icons.dark_mode,
                              color: isDark ? Colors.amber : Colors.black54,
                              size: 22,
                            ),
                            onPressed: widget.onThemeToggle,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Task Input Form section
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.add, color: isDark ? Colors.grey.shade400 : Colors.grey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                            decoration: InputDecoration(
                              hintText: 'Add a task..',
                              border: InputBorder.none,
                              hintStyle: TextStyle(
                                color: isDark ? Colors.grey.shade600 : Colors.grey,
                              ),
                            ),
                            onSubmitted: (_) => _addTask(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Task List display section
                  Expanded(
                    child: _tasks.isEmpty
                        ? Center(
                            child: Text(
                              'No tasks yet. Add some tasks to get started!',
                              style: TextStyle(
                                fontSize: 16,
                                color: isDark ? Colors.grey.shade500 : Colors.grey,
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: _tasks.length,
                            itemBuilder: (context, index) {
                              final task = _tasks[index];
                              return Container(
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: isDark
                                          ? Colors.black.withValues(alpha: 0.2)
                                          : Colors.grey.withValues(alpha: 0.04),
                                      spreadRadius: 1,
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ListTile(
                                  leading: GestureDetector(
                                    onTap: () => _toggleTaskCompletion(index),
                                    child: Icon(
                                      task.isCompleted
                                          ? Icons.check_circle
                                          : Icons.circle_outlined,
                                      color: task.isCompleted
                                          ? Colors.deepPurple.shade300
                                          : (isDark ? Colors.grey.shade600 : Colors.grey),
                                    ),
                                  ),
                                  title: Text(
                                    task.title,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: task.isCompleted
                                          ? Colors.grey
                                          : (isDark ? Colors.white : Colors.black87),
                                      decoration: task.isCompleted
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                    ),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: Icon(
                                          task.isFavorite ? Icons.star : Icons.star_border,
                                          color: task.isFavorite ? Colors.amber : Colors.grey.shade400,
                                        ),
                                        onPressed: () => _toggleFavorite(index),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                        onPressed: () => _deleteTask(index),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}