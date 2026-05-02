import 'package:shared_preferences/shared_preferences.dart';

class SavedPlansStore {
  static const _key = 'saved_plan_ids';

  static Future<Set<String>> getSavedIds() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? const <String>[];
    return list.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet();
  }

  static Future<bool> isSaved(String id) async {
    final ids = await getSavedIds();
    return ids.contains(id);
  }

  static Future<Set<String>> toggleSaved(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = await getSavedIds();
    if (ids.contains(id)) {
      ids.remove(id);
    } else {
      ids.add(id);
    }
    await prefs.setStringList(_key, ids.toList()..sort());
    return ids;
  }

  static Future<void> remove(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = await getSavedIds();
    ids.remove(id);
    await prefs.setStringList(_key, ids.toList()..sort());
  }
}

