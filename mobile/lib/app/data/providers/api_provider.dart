import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../service/storage_service.dart';
import '../models/health_status.dart';

/// One Dio client for every call to the NestJS backend.
/// Add a method here for each new endpoint (login, levels, words, scores...).
class ApiProvider {
  ApiProvider(this._storage, {Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 5),
              receiveTimeout: const Duration(seconds: 10),
            )) {
    // Send the saved JWT with every request (once login exists)
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.readToken();
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
    ));
  }

  final StorageService _storage;
  final Dio _dio;

  /// Backend URL (every route starts with /api).
  /// Real phone: flutter run --dart-define=API_URL=http://192.168.1.20:3000/api
  static String get baseUrl {
    const fromDefine = String.fromEnvironment('API_URL');
    if (fromDefine.isNotEmpty) return fromDefine;

    // The Android emulator reaches your computer's localhost at 10.0.2.2
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  // ---------- Health ----------

  Future<HealthStatus> health() async {
    final res = await _dio.get<Map<String, dynamic>>('/health');
    return HealthStatus.fromJson(res.data!);
  }
}
