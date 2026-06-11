import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Compiled-time API base URL. Web uses localhost:8080 by default.
class ApiConfig {
  ApiConfig._();
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );
}

/// Injected token store. Holds the current JWT in memory and in
/// secure storage. Riverpod-friendly: anything that watches it
/// rebuilds when the user logs in/out.
class TokenStore {
  TokenStore(this._storage);
  final FlutterSecureStorage _storage;

  static const _key = 'jwt';
  String? _cached;

  Future<String?> read() async {
    if (_cached != null) return _cached;
    _cached = await _storage.read(key: _key);
    return _cached;
  }

  Future<void> write(String token) async {
    _cached = token;
    await _storage.write(key: _key, value: token);
  }

  Future<void> clear() async {
    _cached = null;
    await _storage.delete(key: _key);
  }
}

/// Single Dio instance with auth interceptor and base configuration.
class ApiClient {
  ApiClient(this._dio);
  final Dio _dio;

  Dio get raw => _dio;

  Future<Response<T>> get<T>(String path, {Map<String, dynamic>? query}) {
    return _dio.get<T>(path, queryParameters: query);
  }

  Future<Response<T>> post<T>(String path, {dynamic data}) {
    return _dio.post<T>(path, data: data);
  }

  Future<Response<T>> delete<T>(String path) {
    return _dio.delete<T>(path);
  }

  Future<Response<T>> postMultipart<T>(
    String path, {
    required Map<String, dynamic> fields,
    List<MultipartFile> files = const [],
  }) {
    final form = FormData();
    fields.forEach((k, v) {
      if (v != null) form.fields.add(MapEntry(k, v.toString()));
    });
    for (final f in files) {
      form.files.add(MapEntry('images', f));
    }
    return _dio.post<T>(path, data: form);
  }

  // ── Interceptor factory ─────────────────────────────────────
  static List<Interceptor> buildInterceptors(TokenStore tokens) {
    return [
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final t = await tokens.read();
          if (t != null && t.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $t';
          }
          handler.next(options);
        },
        onError: (e, handler) {
          // Surface 401 cleanly: clear token. Routes will redirect to login.
          if (e.response?.statusCode == 401) {
            tokens.clear();
          }
          handler.next(e);
        },
      ),
      LogInterceptor(
        request: false,
        requestBody: false,
        responseBody: false,
        error: true,
      ),
    ];
  }
}

// ── Riverpod providers ─────────────────────────────────────────

final secureStorageProvider = Provider<FlutterSecureStorage>((_) {
  return const FlutterSecureStorage(
    webOptions: WebOptions(dbName: 'lenouveaucoin', publicKey: 'lnc-key'),
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
});

final tokenStoreProvider = Provider<TokenStore>((ref) {
  return TokenStore(ref.watch(secureStorageProvider));
});

final dioProvider = Provider<Dio>((ref) {
  final d = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      validateStatus: (s) => s != null && s < 500,
    ),
  );
  d.interceptors.addAll(ApiClient.buildInterceptors(ref.watch(tokenStoreProvider)));
  return d;
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(dioProvider));
});
