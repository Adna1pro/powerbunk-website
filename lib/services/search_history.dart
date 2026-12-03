import 'package:shared_preferences/shared_preferences.dart';

/// Last few things the host searched for, kept on this phone only.
class SearchHistory {
  static const String _key = 'recent_searches_v1';
  static const int _max = 6;

  Future<List<String>> load() async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      return p.getStringList(_key) ?? const [];
    } catch (_) {
      return const [];
    }
  }

  Future<List<String>> add(String query) async {
    final String t = query.trim();
    final List<String> cur = await load();
    if (t.isEmpty) return cur;
    final List<String> next = [
      t,
      ...cur.where((e) => e.toLowerCase() != t.toLowerCase()),
    ].take(_max).toList();
    await _save(next);
    return next;
  }

  Future<List<String>> remove(String query) async {
    final List<String> next = (await load()).where((e) => e != query).toList();
    await _save(next);
    return next;
  }

  Future<void> clear() => _save(const []);

  Future<void> _save(List<String> list) async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      await p.setStringList(_key, list);
    } catch (_) {}
  }
}