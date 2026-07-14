// lib/services/history_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/prediction_model.dart';

class HistoryService {
  static const _key = 'fl_history';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<void> savePrediction(PredictionModel prediction) async {
    final prefs = await _prefs;
    final list = _load(prefs);
    list.insert(0, prediction.toMap());
    // Keep max 500 records
    final trimmed = list.length > 500 ? list.sublist(0, 500) : list;
    await prefs.setString(_key, jsonEncode(trimmed));
  }

  Future<List<PredictionModel>> getAllHistory(String userId) async {
    final prefs = await _prefs;
    final list = _load(prefs);
    return list
        .where((h) => (h as Map)['userId'] == userId)
        .map((h) {
          try {
            return PredictionModel.fromMap(Map<String, dynamic>.from(h as Map));
          } catch (_) {
            return null;
          }
        })
        .whereType<PredictionModel>()
        .toList();
  }

  Future<void> clearHistory(String userId) async {
    final prefs = await _prefs;
    final list = _load(prefs);
    final filtered =
        list.where((h) => (h as Map)['userId'] != userId).toList();
    await prefs.setString(_key, jsonEncode(filtered));
  }

  List<dynamic> _load(SharedPreferences prefs) {
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      return jsonDecode(raw) as List<dynamic>;
    } catch (_) {
      return [];
    }
  }
}
