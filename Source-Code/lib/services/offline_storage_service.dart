import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../screens/survey_details_screen.dart';

class OfflineStorageService {
  static const _surveysKey = 'offline_surveys_v1';

  static Future<List<SurveyData>> loadSurveys(List<SurveyData> fallback) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_surveysKey);
    if (raw == null || raw.isEmpty) {
      await saveSurveys(fallback);
      return List<SurveyData>.from(fallback);
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => SurveyData.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveSurveys(List<SurveyData> surveys) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(surveys.map((s) => s.toJson()).toList());
    await prefs.setString(_surveysKey, encoded);
  }
}
