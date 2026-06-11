import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/dio_client.dart';
import '../../core/errors/api_exception.dart';
import '../../shared/models/user.dart';

/// Holds the currently authenticated user, or `null` if logged out.
class AuthController extends StateNotifier<AsyncValue<AppUser?>> {
  AuthController(this._api, this._tokens) : super(const AsyncValue.data(null)) {
    _bootstrap();
  }

  final ApiClient _api;
  final TokenStore _tokens;

  Future<void> _bootstrap() async {
    state = const AsyncValue.loading();
    final t = await _tokens.read();
    if (t == null || t.isEmpty) {
      state = const AsyncValue.data(null);
      return;
    }
    try {
      final r = await _api.get<Map<String, dynamic>>('/api/users/me');
      if (r.statusCode == 200 && r.data != null) {
        state = AsyncValue.data(AppUser.fromJson(r.data!));
      } else {
        await _tokens.clear();
        state = const AsyncValue.data(null);
      }
    } catch (e, st) {
      await _tokens.clear();
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = const AsyncValue.loading();
    try {
      final r = await _api.post<Map<String, dynamic>>(
        '/api/auth/login',
        data: {'email': email, 'password': password},
      );
      if (r.statusCode == 200 && r.data != null) {
        final auth = AuthResponse.fromJson(r.data!);
        await _tokens.write(auth.token);
        state = AsyncValue.data(auth.user);
      } else {
        throw mapDioError('login_failed', status: r.statusCode);
      }
    } on DioException catch (e) {
      state = AsyncValue.error(
        mapDioError(e, status: e.response?.statusCode),
        StackTrace.current,
      );
      rethrow;
    }
  }

  Future<void> register({
    required String email,
    required String password,
    required String name,
  }) async {
    state = const AsyncValue.loading();
    try {
      final r = await _api.post<Map<String, dynamic>>(
        '/api/auth/register',
        data: {'email': email, 'password': password, 'name': name},
      );
      if (r.statusCode == 201 && r.data != null) {
        final auth = AuthResponse.fromJson(r.data!);
        await _tokens.write(auth.token);
        state = AsyncValue.data(auth.user);
      } else {
        throw mapDioError('register_failed', status: r.statusCode);
      }
    } on DioException catch (e) {
      state = AsyncValue.error(
        mapDioError(e, status: e.response?.statusCode),
        StackTrace.current,
      );
      rethrow;
    }
  }

  Future<void> logout() async {
    await _tokens.clear();
    state = const AsyncValue.data(null);
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<AppUser?>>((ref) {
  return AuthController(
    ref.watch(apiClientProvider),
    ref.watch(tokenStoreProvider),
  );
});

/// Convenience: current user (null if loading / logged out).
final currentUserProvider = Provider<AppUser?>((ref) {
  return ref.watch(authControllerProvider).value;
});
