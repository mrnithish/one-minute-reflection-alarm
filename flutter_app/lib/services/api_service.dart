import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:3000/api'; // Change to your backend URL
  late Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    // Add interceptor for auth token
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('auth_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          // Token expired or invalid
          _clearAuth();
        }
        return handler.next(error);
      },
    ));
  }

  Future<void> _clearAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
  }

  // Auth endpoints
  Future<Map<String, dynamic>> googleSignIn(String idToken) async {
    try {
      final response = await _dio.post('/auth/google', data: {'idToken': idToken});
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final response = await _dio.get('/auth/me');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Reflection endpoints
  Future<Map<String, dynamic>> createReflection({
    required String prompt,
    required String responseText,
    String? audioUrl,
    List<String>? themes,
    String? localId,
  }) async {
    try {
      final response = await _dio.post('/reflections', data: {
        'prompt': prompt,
        'response_text': responseText,
        'response_audio_url': audioUrl,
        'themes': themes,
        'local_id': localId,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getReflections({
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final response = await _dio.get('/reflections', queryParameters: {
        'page': page,
        'limit': limit,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getReflection(String id) async {
    try {
      final response = await _dio.get('/reflections/$id');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> syncReflections(List<Map<String, dynamic>> reflections) async {
    try {
      final response = await _dio.post('/reflections/sync', data: {
        'reflections': reflections,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<String>> getRecentPrompts({int limit = 7}) async {
    try {
      final response = await _dio.get('/reflections/recent/prompts', queryParameters: {
        'limit': limit,
      });
      return List<String>.from(response.data['prompts']);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteReflection(String id) async {
    try {
      await _dio.delete('/reflections/$id');
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Insights endpoints
  Future<Map<String, dynamic>> getWeeklyInsights({String? weekStart}) async {
    try {
      final response = await _dio.get('/insights/weekly', queryParameters: {
        if (weekStart != null) 'week_start': weekStart,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getMonthlyInsights({int? month, int? year}) async {
    try {
      final response = await _dio.get('/insights/monthly', queryParameters: {
        if (month != null) 'month': month,
        if (year != null) 'year': year,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Upload endpoints
  Future<Map<String, dynamic>> uploadAudio(String filePath) async {
    try {
      final formData = FormData.fromMap({
        'audio': await MultipartFile.fromFile(filePath),
      });
      final response = await _dio.post('/upload/audio', data: formData);
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> getAudioSignedUrl(String key) async {
    try {
      final response = await _dio.get('/upload/audio/$key');
      return response.data['url'];
    } catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(dynamic error) {
    if (error is DioException) {
      if (error.response != null) {
        return error.response?.data['error'] ?? 'An error occurred';
      } else if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return 'Connection timeout. Please check your internet connection.';
      } else if (error.type == DioExceptionType.unknown) {
        return 'No internet connection. Your reflection will be saved offline.';
      }
    }
    return error.toString();
  }
}


