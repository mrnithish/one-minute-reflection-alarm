import 'package:hive_flutter/hive_flutter.dart';
import '../models/reflection_model.dart';
import '../models/reflection_model.g.dart';

class StorageService {
  static const String reflectionsBoxName = 'reflections';
  static const String settingsBoxName = 'settings';
  static Box<ReflectionModel>? _reflectionsBox;
  static Box? _settingsBox;

  static Future<void> init() async {
    // Register Hive adapter
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ReflectionModelAdapter());
    }
    
    _reflectionsBox = await Hive.openBox<ReflectionModel>(reflectionsBoxName);
    _settingsBox = await Hive.openBox(settingsBoxName);
  }

  // Reflection storage
  static Future<void> saveReflection(ReflectionModel reflection) async {
    await _reflectionsBox?.put(reflection.localId, reflection);
  }

  static Future<List<ReflectionModel>> getReflections() async {
    return _reflectionsBox?.values.toList() ?? [];
  }

  static Future<ReflectionModel?> getReflection(String localId) async {
    return _reflectionsBox?.get(localId);
  }

  static Future<List<ReflectionModel>> getUnsyncedReflections() async {
    final all = await getReflections();
    return all.where((r) => !r.synced).toList();
  }

  static Future<void> markReflectionSynced(String localId, String serverId) async {
    final reflection = await getReflection(localId);
    if (reflection != null) {
      reflection.synced = true;
      reflection.serverId = serverId;
      await saveReflection(reflection);
    }
  }

  static Future<void> deleteReflection(String localId) async {
    await _reflectionsBox?.delete(localId);
  }

  static Future<void> clearAllReflections() async {
    await _reflectionsBox?.clear();
  }

  // Settings storage
  static Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox?.put(key, value);
  }

  static T? getSetting<T>(String key, {T? defaultValue}) {
    return _settingsBox?.get(key, defaultValue: defaultValue) as T?;
  }

  static Future<void> clearSettings() async {
    await _settingsBox?.clear();
  }
}

