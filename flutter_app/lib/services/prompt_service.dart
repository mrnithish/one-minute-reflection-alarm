import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class PromptService {
  static List<String> _prompts = [];
  static final ApiService _apiService = ApiService();

  static Future<void> init() async {
    await _loadPrompts();
  }

  static Future<void> _loadPrompts() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/prompts.json');
      final List<dynamic> jsonData = json.decode(jsonString);
      _prompts = jsonData.cast<String>();
    } catch (e) {
      // Fallback prompts if file not found
      _prompts = [
        "What made you smile today?",
        "What are you grateful for right now?",
        "What did you learn about yourself today?",
        "What moment brought you peace?",
        "What are you looking forward to?",
      ];
    }
  }

  static Future<String> getPersonalizedPrompt() async {
    try {
      // Get recent prompts from server to avoid repetition
      final recentPrompts = await _apiService.getRecentPrompts(limit: 7);
      
      // Filter out recent prompts
      final availablePrompts = _prompts.where(
        (prompt) => !recentPrompts.contains(prompt),
      ).toList();

      // If all prompts were recent, use all prompts
      final candidates = availablePrompts.isNotEmpty ? availablePrompts : _prompts;

      // Select random prompt
      candidates.shuffle();
      return candidates.first;
    } catch (e) {
      // If offline or error, use local prompts
      _prompts.shuffle();
      return _prompts.first;
    }
  }

  static String getRandomPrompt() {
    if (_prompts.isEmpty) {
      return "What are you grateful for today?";
    }
    _prompts.shuffle();
    return _prompts.first;
  }

  static List<String> getAllPrompts() {
    return List.unmodifiable(_prompts);
  }
}


