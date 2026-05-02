import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/constants.dart';
import '../models/user_model.dart';
import '../services/supabase_service.dart';

/// Authentication state provider using ChangeNotifier
class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  // ── Getters ──
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;
  bool get isInitialized => _isInitialized;

  // ── Initialize ──
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final currentUser = SupabaseService.currentUser;
      if (currentUser != null) {
        await _fetchUserProfile(currentUser.id);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  // ── Sign Up ──
  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await SupabaseService.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );

      if (response.user != null) {
        _user = UserModel(
          id: response.user!.id,
          email: email,
          fullName: fullName,
          createdAt: DateTime.now(),
        );
        _setLoading(false);
        return true;
      }

      _error = 'Sign up failed. Please try again.';
      _setLoading(false);
      return false;
    } catch (e) {
      _error = _parseAuthError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // ── Sign In ──
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await SupabaseService.signIn(
        email: email,
        password: password,
      );

      if (response.user != null) {
        await _fetchUserProfile(response.user!.id);
        _setLoading(false);
        return true;
      }

      _error = 'Sign in failed. Please try again.';
      _setLoading(false);
      return false;
    } catch (e) {
      _error = _parseAuthError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // ── Sign Out ──
  Future<void> signOut() async {
    _setLoading(true);
    try {
      await SupabaseService.signOut();
      _user = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.keyUserId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  // ── Reset Password ──
  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    _clearError();

    try {
      await SupabaseService.resetPassword(email);
      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // ── Update Profile ──
  Future<bool> updateProfile({
    String? fullName,
    String? avatarUrl,
  }) async {
    if (_user == null) return false;

    _setLoading(true);
    _clearError();

    try {
      final updates = <String, dynamic>{};
      if (fullName != null) updates['full_name'] = fullName;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

      await SupabaseService.from('users')
          .update(updates)
          .eq('id', _user!.id);

      _user = _user!.copyWith(
        fullName: fullName ?? _user!.fullName,
        avatarUrl: avatarUrl ?? _user!.avatarUrl,
      );

      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // ── Increment AI Usage ──
  Future<void> incrementAiUsage() async {
    if (_user == null) return;

    final newCount = _user!.aiCreditsUsed + 1;
    _user = _user!.copyWith(aiCreditsUsed: newCount);
    notifyListeners();

    try {
      await SupabaseService.from('users')
          .update({'ai_credits_used': newCount})
          .eq('id', _user!.id);
    } catch (e) {
      // Silently fail — local state already updated
    }
  }

  // ── Private Helpers ──
  Future<void> _fetchUserProfile(String userId) async {
    try {
      final data = await SupabaseService.from('users')
          .select()
          .eq('id', userId)
          .single();

      _user = UserModel.fromJson(data);
    } catch (e) {
      // If user profile doesn't exist in DB yet, create it
      final authUser = SupabaseService.currentUser;
      if (authUser != null) {
        final fullName = authUser.userMetadata?['full_name'] as String? ?? 'Student';
        final email = authUser.email ?? '';

        // Try to create the row in the database
        try {
          await SupabaseService.from('users').upsert({
            'id': authUser.id,
            'email': email,
            'full_name': fullName,
            'plan_type': 'free',
            'ai_credits_used': 0,
            'ai_credits_limit': AppConstants.freePlanDailyCredits,
            'created_at': DateTime.now().toIso8601String(),
          });
        } catch (_) {
          // Ignore if upsert fails (e.g. RLS blocks it — the trigger will handle it)
        }

        _user = UserModel(
          id: authUser.id,
          email: email,
          fullName: fullName,
          createdAt: DateTime.now(),
        );
      }
    }
  }

  String _parseAuthError(String error) {
    if (error.contains('Invalid login')) return 'Invalid email or password';
    if (error.contains('User already')) return 'An account with this email already exists';
    if (error.contains('Email not confirmed')) return 'Please verify your email first';
    if (error.contains('rate limit')) return 'Too many attempts. Please wait a moment.';
    return 'Something went wrong. Please try again.';
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
