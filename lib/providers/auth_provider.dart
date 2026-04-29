import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile.dart';
import '../services/supabase_service.dart';

/// Supabase service provider
final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService();
});

/// Auth state provider - Supabase auth durumunu dinler
final authStateProvider = StreamProvider<AuthState>((ref) {
  final service = ref.read(supabaseServiceProvider);
  return service.authStateChanges;
});

/// Mevcut kullanıcı profili provider
final profileProvider = FutureProvider<Profile?>((ref) async {
  // Auth state değişince profili yeniden çek
  ref.watch(authStateProvider);
  final service = ref.read(supabaseServiceProvider);
  return service.getCurrentProfile();
});

/// Admin kontrolü provider
final isAdminProvider = FutureProvider<bool>((ref) async {
  final profile = await ref.watch(profileProvider.future);
  return profile?.isAdmin ?? false;
});

/// Auth işlemleri için notifier
class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  final SupabaseService _service;

  AuthNotifier(this._service) : super(const AsyncData(null));

  Future<String?> signUp({
    required String email,
    required String password,
    required String username,
    String role = 'user',
  }) async {
    state = const AsyncLoading();
    try {
      await _service.signUp(
        email: email,
        password: password,
        username: username,
        role: role,
      );
      state = const AsyncData(null);
      return null;
    } on AuthException catch (e) {
      state = AsyncError(e, StackTrace.current);
      return e.message;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      return e.toString();
    }
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      await _service.signIn(email: email, password: password);
      state = const AsyncData(null);
      return null;
    } on AuthException catch (e) {
      state = AsyncError(e, StackTrace.current);
      return e.message;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      return e.toString();
    }
  }

  Future<void> signOut() async {
    await _service.signOut();
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
  return AuthNotifier(ref.read(supabaseServiceProvider));
});
