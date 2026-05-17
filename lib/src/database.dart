import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class GameDatabase {
  static const String _highScoresKey = 'high_scores';
  static const String _progressKey = 'progress';
  static const String _settingsKey = 'settings';

  Future<void> addHighScore(String playerName, int score, int level) async {
    final prefs = await SharedPreferences.getInstance();
    final scores = _loadScores(prefs);
    scores.add({'player_name': playerName, 'score': score, 'level': level, 'date': DateTime.now().toIso8601String()});
    scores.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
    if (scores.length > 10) scores.removeRange(10, scores.length);
    await prefs.setString(_highScoresKey, jsonEncode(scores));
  }

  Future<List<Map<String, dynamic>>> getHighScores({int limit = 10}) async {
    final prefs = await SharedPreferences.getInstance();
    final scores = _loadScores(prefs);
    return scores.take(limit).toList();
  }

  List<Map<String, dynamic>> _loadScores(SharedPreferences prefs) {
    final raw = prefs.getString(_highScoresKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<int> getProgress([String playerName = 'Player']) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_progressKey\_$playerName');
    if (raw == null) return 1;
    try {
      return int.parse(raw);
    } catch (_) {
      return 1;
    }
  }

  Future<void> saveProgress(int level, [String playerName = 'Player']) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getProgress(playerName);
    if (level > current) {
      await prefs.setString('$_progressKey\_$playerName', level.toString());
    }
  }

  Future<String?> getSetting(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_settingsKey\_$key');
  }

  Future<void> setSetting(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_settingsKey\_$key', value);
  }
}
