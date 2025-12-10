import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final ThemeController themeController = Get.put(ThemeController());
  final TaskController taskController = Get.put(TaskController());

  @override
  Widget build(BuildContext context) {
    return Obx(() => GetMaterialApp(
          title: 'Task Manager Pro',
          debugShowCheckedModeBanner: false,
          theme: _buildLightTheme(),
          darkTheme: _buildDarkTheme(),
          themeMode:
              themeController.isDarkMode.value ? ThemeMode.dark : ThemeMode.light,
          initialRoute: '/splash',
          getPages: [
            GetPage(
              name: '/splash',
              page: () => SplashScreen(),
              transition: Transition.fadeIn,
            ),
            GetPage(
              name: '/home',
              page: () => HomeScreen(),
              transition: Transition.fadeIn,
            ),
            GetPage(
              name: '/add-task',
              page: () => AddTaskScreen(),
              transition: Transition.rightToLeft,
            ),
            GetPage(
              name: '/task-details',
              page: () => TaskDetailsScreen(),
              transition: Transition.rightToLeft,
            ),
          ],
        ));
  }

  ThemeData _buildLightTheme() {
    return ThemeData.light().copyWith(
      primaryColor: const Color(0xFF6C63FF),
      scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF6C63FF),
        secondary: Color(0xFF4CAF50),
        surface: Colors.white,
      ),
      cardTheme: const CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        color: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Color(0xFF6C63FF),
        foregroundColor: Colors.white,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6C63FF),
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
        ),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData.dark().copyWith(
      primaryColor: const Color(0xFF6C63FF),
      scaffoldBackgroundColor: const Color(0xFF121212),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF6C63FF),
        secondary: Color(0xFF4CAF50),
        surface: Color(0xFF1E1E1E),
      ),
      cardTheme: const CardThemeData(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        color: Color(0xFF1E1E1E),
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF2C2C2C),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF3C3C3C)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6C63FF),
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
        ),
      ),
    );
  }
}

// ============================================
// MODEL
// ============================================
class Task {
  String id;
  String title;
  String description;
  bool isCompleted;
  String priority;
  String category;
  DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.priority = 'Medium',
    this.category = 'General',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'isCompleted': isCompleted,
    'priority': priority,
    'category': category,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    isCompleted: json['isCompleted'],
    priority: json['priority'],
    category: json['category'],
    createdAt: DateTime.parse(json['createdAt']),
  );
}

// ============================================
// CONTROLLERS
// ============================================
class TaskController extends GetxController {
  final tasks = <Task>[].obs;
  final filteredTasks = <Task>[].obs;
  final storage = GetStorage();
  final searchQuery = ''.obs;
  final selectedCategory = 'All'.obs;
  final selectedPriority = 'All'.obs;

  final categories = ['All', 'Work', 'Personal', 'Shopping', 'Health', 'General'].obs;
  final priorities = ['All', 'High', 'Medium', 'Low'].obs;

  @override
  void onInit() {
    super.onInit();
    loadTasks();
  }

  void loadTasks() {
    final data = storage.read('tasks');
    if (data != null) {
      tasks.value = (data as List).map((e) => Task.fromJson(e)).toList();
      applyFilters();
    }
  }

  void saveTasks() {
    storage.write('tasks', tasks.map((e) => e.toJson()).toList());
  }

  void addTask(Task task) {
    tasks.add(task);
    saveTasks();
    applyFilters();
    Get.snackbar(
      'Success',
      'Task added successfully!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade400,
      colorText: Colors.white,
      duration: Duration(seconds: 2),
      margin: EdgeInsets.all(16),
      borderRadius: 12,
      icon: Icon(Icons.check_circle, color: Colors.white),
    );
  }

  void updateTask(Task task) {
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      tasks[index] = task;
      saveTasks();
      applyFilters();
    }
  }

  void deleteTask(String id) {
    tasks.removeWhere((task) => task.id == id);
    saveTasks();
    applyFilters();
    Get.snackbar(
      'Deleted',

'Task removed successfully!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade400,
      colorText: Colors.white,
      duration: Duration(seconds: 2),
      margin: EdgeInsets.all(16),
      borderRadius: 12,
      icon: Icon(Icons.delete_outline, color: Colors.white),
    );
  }

  void toggleTaskStatus(String id) {
    final task = tasks.firstWhere((t) => t.id == id);
    task.isCompleted = !task.isCompleted;
    saveTasks();
    applyFilters();
  }

  void searchTasks(String query) {
    searchQuery.value = query;
    applyFilters();
  }

  void filterByCategory(String category) {
    selectedCategory.value = category;
    applyFilters();
  }

  void filterByPriority(String priority) {
    selectedPriority.value = priority;
    applyFilters();
  }

  void applyFilters() {
    filteredTasks.value = tasks.where((task) {
      final matchesSearch = task.title.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          task.description.toLowerCase().contains(searchQuery.value.toLowerCase());
      final matchesCategory = selectedCategory.value == 'All' || task.category == selectedCategory.value;
      final matchesPriority = selectedPriority.value == 'All' || task.priority == selectedPriority.value;
      return matchesSearch && matchesCategory && matchesPriority;
    }).toList();
  }

  Color getPriorityColor(String priority) {
    switch (priority) {
      case 'High':
        return Colors.red;
      case 'Medium':
        return Colors.orange;
      case 'Low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData getCategoryIcon(String category) {
    switch (category) {
      case 'Work':
        return Icons.work_outline;
      case 'Personal':
        return Icons.person_outline;
      case 'Shopping':
        return Icons.shopping_bag_outlined;
      case 'Health':
        return Icons.favorite_border;
      default:
        return Icons.task_alt;
    }
  }
}

class ThemeController extends GetxController {
  final isDarkMode = false.obs;
  final storage = GetStorage();

  @override
  void onInit() {
    super.onInit();
    isDarkMode.value = storage.read('isDarkMode') ?? false;
  }

  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
    storage.write('isDarkMode', isDarkMode.value);
    Get.snackbar(
      'Theme Changed',
      'Switched to ${isDarkMode.value ? "Dark" : "Light"} mode',
      snackPosition: SnackPosition.BOTTOM,
      duration: Duration(seconds: 1),
      margin: EdgeInsets.all(16),
      borderRadius: 12,
    );
  }
}

// ============================================
// SCREENS
// ============================================
class SplashScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    Future.delayed(Duration(seconds: 3), () {
      Get.offNamed('/home');
    });

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6C63FF), Color(0xFF4834DF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: Duration(seconds: 2),
                builder: (context, double value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Container(
                      padding: EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,

),
                      child: Icon(
                        Icons.task_alt,
                        size: 80,
                        color: Colors.white,
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 24),
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: Duration(milliseconds: 1500),
                builder: (context, double value, child) {
                  return Opacity(
                    opacity: value,
                    child: Text(
                      'Task Manager Pro',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 8),
              Text(
                'Organize your life, one task at a time',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w300,
                ),
              ),
              SizedBox(height: 40),
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                strokeWidth: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final TaskController taskController = Get.find();
  final ThemeController themeController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Tasks', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Obx(() => Container(
            margin: EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: Icon(
                themeController.isDarkMode.value ? Icons.light_mode : Icons.dark_mode,
              ),
              onPressed: () => themeController.toggleTheme(),
              tooltip: 'Toggle Theme',
            ),
          )),
        ],
      ),
      body: Column(
        children: [
          // Stats Card
          Container(
            margin: EdgeInsets.all(16),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF4834DF)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF6C63FF).withOpacity(0.3),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Obx(() {
              final total = taskController.tasks.length;
              final completed = taskController.tasks.where((t) => t.isCompleted).length;
              final pending = total - completed;
              
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(Icons.assignment_outlined, 'Total', total.toString()),
                  Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
                  _buildStatItem(Icons.check_circle_outline, 'Completed', completed.toString()),
                  Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
                  _buildStatItem(Icons.pending_outlined, 'Pending', pending.toString()),
                ],
              );
            }),
          ),

// Search Bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: (value) => taskController.searchTasks(value),
              decoration: InputDecoration(
                hintText: 'Search tasks...',
                prefixIcon: Icon(Icons.search, color: Color(0xFF6C63FF)),
                suffixIcon: Obx(() => taskController.searchQuery.value.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear),
                        onPressed: () => taskController.searchTasks(''),
                      )
                    : SizedBox()),
              ),
            ),
          ),
          SizedBox(height: 16),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text('Category: ', style: TextStyle(fontWeight: FontWeight.w600)),
                SizedBox(width: 8),
                Obx(() => Wrap(
                  spacing: 8,
                  children: taskController.categories.map((cat) {
                    final isSelected = taskController.selectedCategory.value == cat;
                    return ChoiceChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (cat != 'All') Icon(
                            taskController.getCategoryIcon(cat),
                            size: 16,
                          ),
                          if (cat != 'All') SizedBox(width: 4),
                          Text(cat),
                        ],
                      ),
                      selected: isSelected,
                      onSelected: (_) => taskController.filterByCategory(cat),
                      backgroundColor: Colors.grey.shade200,
                      selectedColor: Color(0xFF6C63FF).withOpacity(0.2),
                      labelStyle: TextStyle(
                        color: isSelected ? Color(0xFF6C63FF) : Colors.black87,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    );
                  }).toList(),
                )),
                SizedBox(width: 16),
                Text('Priority: ', style: TextStyle(fontWeight: FontWeight.w600)),
                SizedBox(width: 8),
                Obx(() => Wrap(
                  spacing: 8,
                  children: taskController.priorities.map((pri) {
                    final isSelected = taskController.selectedPriority.value == pri;
                    return ChoiceChip(
                      label: Text(pri),
                      selected: isSelected,
                      onSelected: (_) => taskController.filterByPriority(pri),
                      backgroundColor: Colors.grey.shade200,
                      selectedColor: Color(0xFF6C63FF).withOpacity(0.2),
                      labelStyle: TextStyle(
                        color: isSelected ? Color(0xFF6C63FF) : Colors.black87,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    );
                  }).toList(),
                )),
              ],
            ),
          ),
          SizedBox(height: 16),

          // Task List
          Expanded(
            child: Obx(() {
              if (taskController.filteredTasks.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox_outlined, size: 100, color: Colors.grey.shade300),

SizedBox(height: 16),
                      Text(
                        taskController.searchQuery.value.isNotEmpty
                            ? 'No tasks found'
                            : 'No tasks yet',
                        style: TextStyle(fontSize: 20, color: Colors.grey, fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: 8),
                      Text(
                        taskController.searchQuery.value.isNotEmpty
                            ? 'Try a different search'
                            : 'Tap + to add your first task',
                        style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: taskController.filteredTasks.length,
                itemBuilder: (context, index) {
                  final task = taskController.filteredTasks[index];
                  return AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    margin: EdgeInsets.only(bottom: 12),
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: task.isCompleted
                              ? Colors.green.withOpacity(0.3)
                              : taskController.getPriorityColor(task.priority).withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        leading: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: taskController.getPriorityColor(task.priority).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            taskController.getCategoryIcon(task.category),
                            color: taskController.getPriorityColor(task.priority),
                            size: 28,
                          ),
                        ),
                        title: Text(
                          task.title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                            color: task.isCompleted ? Colors.grey : null,
                          ),
                        ),
                        subtitle: Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: taskController.getPriorityColor(task.priority).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.flag,

size: 12,
                                      color: taskController.getPriorityColor(task.priority),
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      task.priority,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: taskController.getPriorityColor(task.priority),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 8),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Color(0xFF6C63FF).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  task.category,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF6C63FF),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Checkbox(
                              value: task.isCompleted,
                              onChanged: (_) => taskController.toggleTaskStatus(task.id),
                              shape: CircleBorder(),
                              activeColor: Colors.green,
                            ),
                            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                          ],
                        ),
                        onTap: () => Get.toNamed('/task-details', arguments: task),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed('/add-task'),
        icon: Icon(Icons.add),
        label: Text('Add Task'),
        elevation: 6,
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }
}

class AddTaskScreen extends StatelessWidget {
  final TaskController taskController = Get.find();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final selectedPriority = 'Medium'.obs;
  final selectedCategory = 'General'.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add New Task', style: TextStyle(fontWeight: FontWeight.bold)),

),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title Section
            Text(
              'Task Title',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                hintText: 'Enter task title',
                prefixIcon: Icon(Icons.title, color: Color(0xFF6C63FF)),
              ),
            ),
            SizedBox(height: 20),

            // Description Section
            Text(
              'Description',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            TextField(
              controller: descriptionController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Enter task description',
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 60),
                  child: Icon(Icons.description, color: Color(0xFF6C63FF)),
                ),
                alignLabelWithHint: true,
              ),
            ),
            SizedBox(height: 20),

            // Priority Section
            Text(
              'Priority Level',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Obx(() => Row(
              children: ['High', 'Medium', 'Low'].map((priority) {
                final isSelected = selectedPriority.value == priority;
                Color priorityColor = priority == 'High'
                    ? Colors.red
                    : priority == 'Medium'
                        ? Colors.orange
                        : Colors.green;
                
                return Expanded(
                  child: GestureDetector(
                    onTap: () => selectedPriority.value = priority,
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 4),
                      padding: EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? priorityColor.withOpacity(0.2)
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? priorityColor : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.flag,
                            color: isSelected ? priorityColor : Colors.grey,
                            size: 28,
                          ),
                          SizedBox(height: 4),
                          Text(
                            priority,
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? priorityColor : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            )),
            SizedBox(height: 20),

            // Category Section
            Text(
              'Category',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),

),
            SizedBox(height: 12),
            Obx(() => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['Work', 'Personal', 'Shopping', 'Health', 'General'].map((category) {
                final isSelected = selectedCategory.value == category;
                return ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        taskController.getCategoryIcon(category),
                        size: 18,
                        color: isSelected ? Color(0xFF6C63FF) : Colors.grey,
                      ),
                      SizedBox(width: 6),
                      Text(category),
                    ],
                  ),
                  selected: isSelected,
                  onSelected: (_) => selectedCategory.value = category,
                  selectedColor: Color(0xFF6C63FF).withOpacity(0.2),
                  backgroundColor: Colors.grey.shade200,
                  labelStyle: TextStyle(
                    color: isSelected ? Color(0xFF6C63FF) : Colors.black87,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                );
              }).toList(),
            )),
            SizedBox(height: 40),

            // Add Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  if (titleController.text.trim().isEmpty) {
                    Get.snackbar(
                      'Error',
                      'Please enter a task title',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.red.shade400,
                      colorText: Colors.white,
                      margin: EdgeInsets.all(16),
                      borderRadius: 12,
                      icon: Icon(Icons.error_outline, color: Colors.white),
                    );
                    return;
                  }
                  final task = Task(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: titleController.text.trim(),
                    description: descriptionController.text.trim(),
                    priority: selectedPriority.value,
                    category: selectedCategory.value,
                    createdAt: DateTime.now(),
                  );
                  taskController.addTask(task);
                  Get.back();
                },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_task, size: 24),
                    SizedBox(width: 8),
                    Text('Create Task', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TaskDetailsScreen extends StatelessWidget {
  final TaskController taskController = Get.find();

  @override
  Widget build(BuildContext context) {
    final Task task = Get.arguments;

    return Scaffold(
      appBar: AppBar(
        title: Text('Task Details', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(Icons.delete_outline),
            onPressed: () {
              Get.dialog(
                AlertDialog(

title: Text('Delete Task'),
                  content: Text('Are you sure you want to delete this task?'),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        taskController.deleteTask(task.id);
                        Get.back();
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: Text('Delete'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF4834DF)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          taskController.getCategoryIcon(task.category),
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildInfoChip(
                        Icons.flag,
                        task.priority,
                        taskController.getPriorityColor(task.priority),
                      ),
                      _buildInfoChip(
                        Icons.category,
                        task.category,
                        Colors.white,
                      ),
                      _buildInfoChip(
                        task.isCompleted ? Icons.check_circle : Icons.pending,
                        task.isCompleted ? 'Completed' : 'Pending',
                        task.isCompleted ? Colors.green : Colors.orange,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Description Section
            Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.description, color: Color(0xFF6C63FF)),

SizedBox(width: 8),
                      Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      task.description.isEmpty ? 'No description provided' : task.description,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: task.description.isEmpty ? Colors.grey : Colors.black87,
                        fontStyle: task.description.isEmpty ? FontStyle.italic : FontStyle.normal,
                      ),
                    ),
                  ),
                  SizedBox(height: 24),

                  // Date Info
                  Row(
                    children: [
                      Icon(Icons.calendar_today, color: Color(0xFF6C63FF)),
                      SizedBox(width: 8),
                      Text(
                        'Created At',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${task.createdAt.toString().split('.')[0]}',
                      style: TextStyle(fontSize: 16, color: Colors.black87),
                    ),
                  ),
                  SizedBox(height: 32),

                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        taskController.toggleTaskStatus(task.id);
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: task.isCompleted ? Colors.orange : Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            task.isCompleted ? Icons.refresh : Icons.check_circle,
                            size: 24,
                          ),
                          SizedBox(width: 8),
                          Text(
                            task.isCompleted ? 'Mark as Pending' : 'Mark as Completed',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}