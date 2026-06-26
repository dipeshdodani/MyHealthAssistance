import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_report.dart';

class StorageService {
  static const _openAiKey = 'openai_api_key';
  static const _deepSeekKey = 'deepseek_api_key';
  static const _providerKey = 'ai_provider';
  static const _userReportKey = 'user_health_report';

  static Future<void> saveOpenAiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_openAiKey, key);
  }

  static Future<String?> getOpenAiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_openAiKey);
  }

  static Future<void> saveDeepSeekKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_deepSeekKey, key);
  }

  static Future<String?> getDeepSeekKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_deepSeekKey);
  }

  static Future<void> saveProvider(String provider) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_providerKey, provider);
  }

  static Future<String> getProvider() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_providerKey) ?? 'openai';
  }

  static Future<bool> hasAnyKey() async {
    final openAi = await getOpenAiKey();
    final deepSeek = await getDeepSeekKey();
    return (openAi?.isNotEmpty ?? false) || (deepSeek?.isNotEmpty ?? false);
  }

  static Future<void> saveUserReport(UserReport report) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userReportKey, jsonEncode(report.toJson()));
  }

  static Future<UserReport?> loadUserReport() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_userReportKey);
    if (json == null) return null;
    try {
      return UserReport.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearUserReport() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userReportKey);
  }

  static Future<bool> hasUploadedReport() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_userReportKey);
  }
}
