import 'package:dolphin/task_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omni_datetime_picker/omni_datetime_picker.dart';
import 'package:confetti/confetti.dart';

class TodoPage extends StatefulWidget {
  final bool darkMode;
  final ValueChanged<bool> onToggleTheme;
  const TodoPage({Key? key, required this.darkMode, required this.onToggleTheme}) : super(key: key);

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  List<Task> _tasks = [];
  List<String> _categories = [];
  String _selectedCategory = "All";
  int getNotificationId(int taskId, int offset) {
    int shortId = (taskId % 100000); 
    return shortId * 32 + offset; 
  }
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _tasks = StorageService.instance.loadTasks();
    _categories = StorageService.instance.loadCategories();
    _confettiController = ConfettiController(duration: const Duration(milliseconds: 500));
  }

  @override
  void dispose() {
    _confettiController.dispose(); // ✅ clean up
    super.dispose();
  }

  // ==================== Helpers ====================
  String _formatDate(DateTime dt) =>
      DateFormat('EEE, MMM d').format(dt);

  String _formatTime(DateTime dt) =>
      DateFormat('hh:mm a').format(dt);

  Future<void> _cancelTaskNotifications(Task task) async {
    await NotificationService.instance.cancelNotification(getNotificationId(task.id, 0));
    for (int i = 1; i <= 6; i++) {
      await NotificationService.instance.cancelNotification(getNotificationId(task.id, i));
    }
  }

  // ==================== Add/Edit Task ====================
  Future<void> _openTaskSheet({Task? task}) async {
    final isEditing = task != null;
    final textController = TextEditingController(text: task?.text ?? "");

    DateTime selectedDateTime = task?.dueDateTime ?? DateTime.now().add(const Duration(minutes: 1));
    String category = (task != null && _categories.contains(task.category))
    ? task.category
    : "All";
    String priority = task?.priority ?? "normal";

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: widget.darkMode ? Colors.grey[900] : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isDark = widget.darkMode;
            final bgColor = isDark ? Colors.grey[900] : Colors.white;
            final textColor = isDark ? Colors.white : Colors.black87;
            final inputBgColor = isDark ? Colors.grey[800] : Colors.grey[100];
            final labelColor = isDark ? Colors.blueAccent : Colors.blue;

            return Container(
              color: bgColor,
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Grab handle
                      Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey[600] : Colors.grey[400],
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),

                      // Title
                      Text(
                        isEditing ? "Edit Task" : "Add Task",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Category & Priority row
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: category,
                              dropdownColor: bgColor,
                              style: TextStyle(color: textColor),
                              items: _categories
                                  .map((c) => DropdownMenuItem(
                                        value: c,
                                        child: Text(c, style: TextStyle(color: textColor)),
                                      ))
                                  .toList(),
                              onChanged: (v) => setModalState(() => category = v!),
                              decoration: InputDecoration(
                                labelText: "Category",
                                labelStyle: TextStyle(color: labelColor),
                                filled: true,
                                fillColor: inputBgColor,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),

                          Container(
                            decoration: BoxDecoration(
                              color: inputBgColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.transparent),
                            ),
                            child: IconButton(
                              icon: Icon(
                                priority == "high"
                                    ? Icons.local_fire_department
                                    : Icons.local_fire_department_outlined,
                                color: priority == "high" ? Colors.red : (isDark ? Colors.grey[400] : Colors.grey),
                              ),
                              tooltip: "High Priority",
                              onPressed: () {
                                setModalState(() {
                                  priority = priority == "high" ? "normal" : "high";
                                });
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: textController,
                        maxLength: 100,
                        cursorColor: Colors.blue,
                        style: TextStyle(color: textColor),
                        decoration: InputDecoration(
                          hintText: "Enter task...",
                          hintStyle: TextStyle(color: isDark ? Colors.grey : null),
                          filled: true,
                          fillColor: inputBgColor,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Modern DateTime Picker
                      OutlinedButton.icon(
                        icon: const Icon(Icons.event, size: 20, color: Colors.blue),
                        label: Text(
                          DateFormat('yyyy-MM-dd hh:mm a').format(selectedDateTime),
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blue,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          side: BorderSide(color: Colors.blue),
                        ),
                        onPressed: () async {
                          final picked = await showOmniDateTimePicker(
                            context: context,
                            initialDate: selectedDateTime,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                            is24HourMode: false,
                            isForce2Digits: true,
                            borderRadius: const BorderRadius.all(Radius.circular(16)),
                            barrierColor: Colors.black.withOpacity(0.5),
                            theme: ThemeData(
                              colorScheme: ColorScheme.light(
                                primary: Colors.blue,
                                onPrimary: Colors.white,
                                surface: Colors.white,
                                onSurface: Colors.black87,
                              ),
                              dialogBackgroundColor: Colors.white,
                            ),
                          );
                          if (picked != null) {
                            setModalState(() => selectedDateTime = picked);
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            final text = textController.text.trim();
                            if (text.isEmpty) return;

                            if (isEditing) {
                              await _cancelTaskNotifications(task!);
                              task.text = text;
                              task.dueDateTime = selectedDateTime;
                              task.category = category;
                              task.priority = priority;
                              await _scheduleTaskNotifications(task);
                            } else {
                              final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
                              final newTask = Task(
                                id: id,
                                text: text,
                                dueDateTime: selectedDateTime,
                                category: category,
                                priority: priority,
                              );
                              _tasks.insert(0, newTask);
                              await _scheduleTaskNotifications(newTask);
                            }

                            await StorageService.instance.saveTasks(_tasks);
                            if (mounted) setState(() {});
                            Navigator.pop(context);
                          },
                          child: Text(
                            isEditing ? "Update Task" : "Add Task",
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ==================== Notifications ====================
  Future<void> _scheduleTaskNotifications(Task task) async {
    final due = task.dueDateTime;
    if (due.isBefore(DateTime.now())) return;

    final interval = task.priority == "high" ? 6 : 12;
    final repeatCount = task.priority == "high" ? 20 : 10; // up to 5 days

    String title = task.text;
    if (task.priority == "high") {
      title = "$title 🔥";
    }

    // Format the body: "10:50 AM • personal"
    String buildBody(DateTime time) {
      final timeLabel = DateFormat('hh:mm a').format(time);
      return "$timeLabel • ${task.category}";
    }

    // Schedule main notification
    await NotificationService.instance.scheduleNotification(
      getNotificationId(task.id, 0),
      title,    // e.g., "Lunch 🔥"
      buildBody(due), // e.g., "10:50 AM • personal"
      due,
    );

    // Schedule repeats
    for (int i = 1; i <= repeatCount; i++) {
      final next = due.add(Duration(hours: interval * i));
      await NotificationService.instance.scheduleNotification(
        getNotificationId(task.id, i),
        title,           // Same title with 🔥
        buildBody(next), // Next time + category
        next,
      );
    }
  }

  Future<void> _toggleComplete(Task task) async {
    final bool willComplete = !task.isComplete;

    setState(() {
      task.isComplete = willComplete;
    });

    // Save updated task list
    await StorageService.instance.saveTasks(_tasks);

    if (willComplete) {
      await _cancelTaskNotifications(task);
      _confettiController.play();
      Future.delayed(const Duration(milliseconds: 500), _confettiController.stop);
    } else {
      await _scheduleTaskNotifications(task);
    }
  }

  Future<void> _removeTask(Task task) async {
    setState(() => _tasks.removeWhere((t) => t.id == task.id));
    await StorageService.instance.saveTasks(_tasks);
    await NotificationService.instance.cancelNotification(task.id);
    for (int i = 1; i <= 6; i++) {
      await NotificationService.instance.cancelNotification(task.id * 10 + i);
    }
  }

  // ==================== Category Management ====================
  Future<void> _openCategoryManager() async {
    final controller = TextEditingController();
    List<String> editableCategories = List.from(_categories);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: widget.darkMode ? Colors.grey[900] : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isDark = widget.darkMode;
            final bgColor = isDark ? Colors.grey[900] : Colors.white;
            final textColor = isDark ? Colors.white : Colors.black87;
            final inputBgColor = isDark ? Colors.grey[800] : Colors.grey[100];

            return Container(
              color: bgColor,
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Grab handle
                      Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey[600] : Colors.grey[400],
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),

                      // Title
                      Text(
                        "Manage Categories",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 16),

                      SizedBox(
                        height: 150, // Fixed height for scrollable area
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: editableCategories.length,
                          itemBuilder: (context, index) {
                            final cat = editableCategories[index];
                            return Card(
                              elevation: 2,
                              color: isDark ? Colors.grey[850] : Colors.blue[50],
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: Icon(Icons.folder, color: Colors.blue),
                                title: Text(
                                  cat,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: textColor,
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, size: 20, color: Colors.blue),
                                      onPressed: cat == "All"
                                          ? null
                                          : () async {
                                              final renameController = TextEditingController(text: cat);
                                              final newName = await showDialog<String>(
                                                context: context,
                                                builder: (context) => AlertDialog(
                                                  backgroundColor: isDark ? Colors.grey[850] : Colors.blue[50],
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(16),
                                                  ),
                                                  title: Text("Rename Category", style: TextStyle(color: textColor)),
                                                  content: TextField(
                                                    controller: renameController,
                                                    cursorColor: Colors.blue,
                                                    style: TextStyle(color: textColor),
                                                    decoration: InputDecoration(
                                                      hintText: "Enter new name",
                                                      hintStyle: TextStyle(color: Colors.grey),
                                                      filled: true,
                                                      fillColor: inputBgColor,
                                                      border: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(12),
                                                      ),
                                                      focusedBorder: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(12),
                                                        borderSide: const BorderSide(
                                                          color: Colors.blue,
                                                          width: 2,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () => Navigator.pop(context),
                                                      child: Text("Cancel", style: TextStyle(color: Colors.blue)),
                                                    ),
                                                    ElevatedButton(
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor: Colors.blue,
                                                      ),
                                                      onPressed: () => Navigator.pop(
                                                        context,
                                                        renameController.text.trim(),
                                                      ),
                                                      child: const Text("Save", style: TextStyle(color: Colors.white)),
                                                    ),
                                                  ],
                                                ),
                                              );
                                              if (newName != null && newName.isNotEmpty) {
                                                setModalState(() {
                                                  editableCategories[index] = newName;
                                                });
                                              }
                                            },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                                      onPressed: cat == "All"
                                          ? null
                                          : () {
                                              setModalState(() {
                                                editableCategories.removeAt(index);
                                              });
                                            },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const Divider(height: 30, thickness: 1, color: Colors.grey),

                      // Add new category
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: controller,
                              style: TextStyle(color: textColor),
                              cursorColor: Colors.blue,
                              decoration: InputDecoration(
                                hintText: "New category",
                                hintStyle: TextStyle(color: Colors.grey),
                                filled: true,
                                fillColor: inputBgColor,
                                contentPadding:
                                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),                          
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Save button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            final newCat = controller.text.trim();
                            if (newCat.isNotEmpty && !editableCategories.contains(newCat)) {
                              editableCategories.add(newCat);
                            }

                            // ✅ Save updated categories (with "All" enforced in StorageService)
                            await StorageService.instance.saveCategories(editableCategories);

                            // ✅ Load current categories before update
                            final oldCategories = _categories;

                            // ✅ Refresh _categories in memory
                            final updatedCategories = StorageService.instance.loadCategories();

                            // ✅ Track if any tasks need updating
                            bool tasksUpdated = false;

                            // ✅ Update tasks if their category was renamed or deleted
                            for (var task in _tasks) {
                              final oldCategory = task.category;

                              // If task's category is not in new list → likely renamed or deleted
                              if (!updatedCategories.contains(oldCategory)) {
                                // Try to match by index: if "Work" was at index 1, and new list has "Job" at index 1 → rename
                                int oldIndex = oldCategories.indexOf(oldCategory);
                                if (oldIndex >= 0 && oldIndex < updatedCategories.length) {
                                  String newSuggested = updatedCategories[oldIndex];
                                  if (newSuggested != oldCategory) {
                                    task.category = newSuggested;
                                    tasksUpdated = true;
                                  }
                                }

                                // If no match, fallback to "All"
                                if (task.category == oldCategory) {
                                  task.category = "All";
                                  tasksUpdated = true;
                                }
                              }
                            }

                            // ✅ Save tasks if any were updated
                            if (tasksUpdated) {
                              await StorageService.instance.saveTasks(_tasks);
                            }

                            // ✅ Update UI state
                            setState(() {
                              _categories = updatedCategories;
                              if (!_categories.contains(_selectedCategory)) {
                                _selectedCategory = "All";
                              }
                            });

                            Navigator.pop(context);
                          },
                          child: const Text(
                            "Save Changes",
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Map<String, List<Task>> _groupTasks(List<Task> tasks) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final yesterday = today.subtract(const Duration(days: 1));

    // Sort all tasks by dueDateTime ascending (earliest first)
    final sortedTasks = List<Task>.from(tasks)..sort((a, b) => a.dueDateTime.compareTo(b.dueDateTime));

    Map<String, List<Task>> grouped = {
      "Pending Tasks": [],
      "Yesterday": [],
      "Today": [],
      "Tomorrow": [],
    };

    for (var task in sortedTasks) {
      final due = DateTime(task.dueDateTime.year, task.dueDateTime.month, task.dueDateTime.day);

      if (task.dueDateTime.isBefore(now) && !task.isComplete) {
        grouped["Pending Tasks"]!.add(task);
      } else if (due == yesterday) {
        grouped["Yesterday"]!.add(task);
      } else if (due == today) {
        grouped["Today"]!.add(task);
      } else if (due == tomorrow) {
        grouped["Tomorrow"]!.add(task);
      } else {
        final formatted = DateFormat('EEE, d MMM').format(due);
        grouped.putIfAbsent(formatted, () => []).add(task);
      }
    }

    // Remove empty groups
    grouped.removeWhere((key, value) => value.isEmpty);
    return grouped;
  }

  Widget buildGroupedTaskList(List<Task> tasks) {
    final groupedTasks = _groupTasks(tasks);

    return ListView(
      children: groupedTasks.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              child: Text(
                entry.key,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: entry.key == "Pending Tasks"
                      ? Colors.red
                      : Colors.grey.shade800,
                ),
              ),
            ),

            // Section Tasks
            ...entry.value.map((task) {
              return GestureDetector(
                onLongPress: () => _openTaskSheet(task: task),
                child: _buildTaskTile(task)
                    .animate()
                    .fade(duration: 300.ms)
                    .moveY(begin: 20, duration: 300.ms),
              );
            }).toList(),
          ],
        );
      }).toList(),
    );
  }

  // ==================== UI ====================
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredTasks = _selectedCategory == "All"
        ? _tasks
        : _tasks.where((t) => t.category == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.blue[50],
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : Colors.blue[50],
        title: Text('Todo',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black)),
        actions: [
          Row(
            children: [
              Text("Dark Mode",
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black)),
              Switch(
                  value: widget.darkMode,
                  activeColor: Colors.blue[100],
                  onChanged: (v) => widget.onToggleTheme(v)),
              const SizedBox(width: 12),
            ],
          )
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: SizedBox(
            height: 50,
            child: Row(
              children: [
                Expanded(
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      final isSelected = cat == _selectedCategory;
                      return ChoiceChip(
                        label: Text(cat, style: GoogleFonts.poppins()),
                        selected: isSelected,
                        selectedColor: isDark ? Colors.grey[700] : Colors.blue[100],
                        onSelected: (_) {
                          setState(() => _selectedCategory = cat);
                        },
                      );
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  tooltip: "Edit Categories",
                  onPressed: _openCategoryManager,
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: filteredTasks.isEmpty
                  ? Center(
                      child: Text('No tasks yet',
                          style: GoogleFonts.poppins(
                            fontSize: 18, color: Colors.grey)))
                : buildGroupedTaskList(filteredTasks),
          ),
          // Confetti overlay
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive, 
              blastDirection: 0,
              maxBlastForce: 30, 
              minBlastForce: 10,
              emissionFrequency: 0.2,
              numberOfParticles: 50,
              gravity: 0.3,
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple,
                Colors.yellow,
              ],
            ),
          ),
        ],
      ),      
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openTaskSheet(),
        backgroundColor: Colors.lightBlue[400],
        shape: const CircleBorder(),
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildTaskTile(Task task) {
    final isCompleted = task.isComplete;

    return Slidable(
      key: Key(task.id.toString()),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        children: [
          CustomSlidableAction(
            onPressed: (context) => _removeTask(task),
            backgroundColor: Colors.red,
            child: const Icon(Icons.delete, color: Colors.white, size: 25),
            borderRadius: BorderRadius.circular(16),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Main Card
          Card(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            color: isCompleted
                ? Colors.grey[300]
                : (Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[850]
                    : Colors.white),
            elevation: 5,
            child: ListTile(
              leading: IconButton(
                icon: FaIcon(
                  isCompleted
                      ? Icons.sentiment_very_satisfied_outlined
                      : FontAwesomeIcons.circle,
                  color: isCompleted ? Colors.black : Colors.grey.shade400,
                ),
                onPressed: () => _toggleComplete(task),
              ),
              title: Text(
                task.text,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                  color: isCompleted ? Colors.black : null,
                ),
              ),
              subtitle: Text(
                '${_formatDate(task.dueDateTime)}, ${_formatTime(task.dueDateTime)}',
                style: GoogleFonts.poppins(color: Colors.grey.shade600),
              ),
            ),
          ),

          // 🔥 Fire Icon Badge (Priority)
          if (task.priority == "high")
            Positioned(
              top: 8,
              right: 2,
              child: Icon(
                Icons.local_fire_department,
                color: Colors.red,
                size: 22,
              ),
            ),

          // 📂 Category Badge (just an example using Chip)
          Positioned(
            bottom: 8,
            right: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                task.category,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
