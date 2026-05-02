import 'package:supabase_flutter/supabase_flutter.dart';
import '../../config/constants.dart';

/// Service for initializing and accessing Supabase client
class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
    );
  }

  // ── Auth Helpers ──
  static User? get currentUser => client.auth.currentUser;
  static String? get currentUserId => currentUser?.id;
  static bool get isLoggedIn => currentUser != null;
  static Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  // ── Auth Methods ──
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final response = await client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );

    // Create user profile in the users table
    if (response.user != null) {
      await client.from('users').insert({
        'id': response.user!.id,
        'email': email,
        'full_name': fullName,
        'plan_type': 'free',
        'ai_credits_used': 0,
        'ai_credits_limit': AppConstants.freePlanDailyCredits,
        'created_at': DateTime.now().toIso8601String(),
      });
    }

    return response;
  }

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  static Future<void> resetPassword(String email) async {
    await client.auth.resetPasswordForEmail(email);
  }

  // ── Database Helpers ──
  static SupabaseQueryBuilder from(String table) => client.from(table);

  // ── Storage Helpers ──
  static SupabaseStorageClient get storage => client.storage;
}
