import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/reflection_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../services/prompt_service.dart';

class ReflectionProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  List<ReflectionModel> _reflections = [];
  String? _todayPrompt;

  bool get isLoading => _isLoading;
  List<ReflectionModel> get reflections => _reflections;
  String? get todayPrompt => _todayPrompt;

  ReflectionProvider() {
    loadReflections();
    loadTodayPrompt();
  }

  Future<void> loadTodayPrompt() async {
    _todayPrompt = await PromptService.getPersonalizedPrompt();
    notifyListeners();
  }

  Future<void> loadReflections() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Load from local storage first
      _reflections = await StorageService.getReflections();
      _reflections.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      // Try to sync with server
      await syncReflections();
    } catch (e) {
      // Continue with local data
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createReflection({
    required String prompt,
    required String responseText,
    String? audioPath,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final wordCount = responseText.split(/\s+/).where((w) => w.isNotEmpty).length;
      final reflection = ReflectionModel(
        localId: DateTime.now().millisecondsSinceEpoch.toString(),
        prompt: prompt,
        responseText: responseText,
        audioPath: audioPath,
        createdAt: DateTime.now(),
        wordCount: wordCount,
      );

      // Save locally first
      await StorageService.saveReflection(reflection);
      _reflections.insert(0, reflection);
      notifyListeners();

      // Try to sync with server
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult != ConnectivityResult.none) {
        await _syncSingleReflection(reflection);
      }
    } catch (e) {
      // Reflection saved locally, will sync later
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _syncSingleReflection(ReflectionModel reflection) async {
    try {
      String? audioUrl;
      if (reflection.audioPath != null) {
        final uploadResult = await _apiService.uploadAudio(reflection.audioPath!);
        audioUrl = uploadResult['url'];
      }

      final result = await _apiService.createReflection(
        prompt: reflection.prompt,
        responseText: reflection.responseText,
        audioUrl: audioUrl,
        localId: reflection.localId,
      );

      reflection.serverId = result['id'];
      reflection.audioUrl = audioUrl ?? reflection.audioUrl;
      reflection.synced = true;
      await StorageService.saveReflection(reflection);
    } catch (e) {
      // Will retry on next sync
    }
  }

  Future<void> syncReflections() async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult == ConnectivityResult.none) {
        return; // No internet
      }

      final unsynced = await StorageService.getUnsyncedReflections();
      if (unsynced.isEmpty) return;

      // Upload audio files first
      for (var reflection in unsynced) {
        if (reflection.audioPath != null && reflection.audioUrl == null) {
          try {
            final uploadResult = await _apiService.uploadAudio(reflection.audioPath!);
            reflection.audioUrl = uploadResult['url'];
            await StorageService.saveReflection(reflection);
          } catch (e) {
            // Continue with other reflections
          }
        }
      }

      // Sync all reflections
      final syncData = unsynced.map((r) => r.toJson()).toList();
      final result = await _apiService.syncReflections(syncData);

      // Update synced status
      for (var syncedItem in result['synced']) {
        if (syncedItem['action'] == 'created' || syncedItem['action'] == 'updated') {
          final reflection = unsynced.firstWhere(
            (r) => r.localId == syncedItem['local_id'],
          );
          reflection.serverId = syncedItem['id'];
          reflection.synced = true;
          await StorageService.saveReflection(reflection);
        }
      }

      // Reload reflections
      await loadReflections();
    } catch (e) {
      // Sync failed, will retry later
    }
  }

  Future<void> deleteReflection(ReflectionModel reflection) async {
    try {
      await StorageService.deleteReflection(reflection.localId);
      _reflections.remove(reflection);

      // Delete from server if synced
      if (reflection.synced && reflection.serverId != null) {
        try {
          await _apiService.deleteReflection(reflection.serverId!);
        } catch (e) {
          // Continue even if server delete fails
        }
      }

      notifyListeners();
    } catch (e) {
      // Handle error
    }
  }
}


