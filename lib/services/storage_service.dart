import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _openAiKey = 'openai_api_key';
  static const _deepSeekKey = 'deepseek_api_key';
  static const _providerKey = 'ai_provider';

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
}
