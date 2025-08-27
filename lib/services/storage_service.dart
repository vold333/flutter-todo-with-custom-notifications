import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../task_model.dart';

class StorageService {
  StorageService._internal();
  static final StorageService instance = StorageService._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ===== Tasks =====
  List<Task> loadTasks() {
    final raw = _prefs?.getString('tasks');
    if (raw == null) return [];
    try {
      final List decoded = jsonDecode(raw);
      return decoded.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTasks(List<Task> tasks) async {
    _prefs ??= await SharedPreferences.getInstance();
    final jsonString = jsonEncode(tasks.map((t) => t.toJson()).toList());
    await _prefs!.setString('tasks', jsonString);
  }

  // ===== Dark Mode =====
  bool loadDarkMode() => _prefs?.getBool('darkMode') ?? false;

  Future<void> saveDarkMode(bool value) async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool('darkMode', value);
  }

  // ===== Categories =====
  List<String> loadCategories() {
    final raw = _prefs?.getStringList('categories');
    if (raw == null || raw.isEmpty) {
      return ["All"];
    }
    // Ensure "All" always exists
    if (!raw.contains("All")) raw.insert(0, "All");
    return raw;
  }

  Future<void> saveCategories(List<String> categories) async {
    _prefs ??= await SharedPreferences.getInstance();
    
    // Remove duplicates
    final uniqueCategories = <String>{};
    final cleanList = <String>[];

    for (var cat in categories) {
      if (cat.trim().isNotEmpty && !uniqueCategories.contains(cat)) {
        uniqueCategories.add(cat);
        cleanList.add(cat);
      }
    }

    // Ensure "All" exists at index 0
    if (!cleanList.contains("All")) {
      cleanList.insert(0, "All");
    } else {
      // Move "All" to front if exists elsewhere
      cleanList.remove("All");
      cleanList.insert(0, "All");
    }

    await _prefs!.setStringList('categories', cleanList);
  }
}
