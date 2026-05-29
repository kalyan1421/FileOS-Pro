import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../../core/services/supabase_service.dart';

enum UserRole {
  superAdmin,
  producer,
  lineProducer,
  firstAD,
  hod,
  accountant,
  investor;

  static UserRole? fromString(String? s) {
    if (s == null) return null;
    return switch (s) {
      'super_admin' => UserRole.superAdmin,
      'producer' => UserRole.producer,
      'line_producer' => UserRole.lineProducer,
      'first_ad' => UserRole.firstAD,
      'hod' => UserRole.hod,
      'accountant' => UserRole.accountant,
      'investor' => UserRole.investor,
      _ => null,
    };
  }

  String get label => switch (this) {
        UserRole.superAdmin => 'Super Admin',
        UserRole.producer => 'Producer',
        UserRole.lineProducer => 'Line Producer',
        UserRole.firstAD => '1st AD',
        UserRole.hod => 'HOD',
        UserRole.accountant => 'Accountant',
        UserRole.investor => 'Investor',
      };
}

class AuthState {
  final sb.User? user;
  final UserRole? role;
  final String? deptCode;
  final String? displayName;
  final bool loading;
  final bool initializing;
  final String? error;

  /// True when the app is running without Supabase configured. The user
  /// can still navigate the shell, but real backend calls are no-ops.
  final bool demoMode;

  const AuthState({
    this.user,
    this.role,
    this.deptCode,
    this.displayName,
    this.loading = false,
    this.initializing = false,
    this.error,
    this.demoMode = false,
  });

  bool get isAuthenticated => user != null || demoMode;

  AuthState copyWith({
    sb.User? user,
    UserRole? role,
    String? deptCode,
    String? displayName,
    bool? loading,
    bool? initializing,
    String? error,
    bool? demoMode,
    bool clearUser = false,
    bool clearError = false,
  }) =>
      AuthState(
        user: clearUser ? null : (user ?? this.user),
        role: clearUser ? null : (role ?? this.role),
        deptCode: clearUser ? null : (deptCode ?? this.deptCode),
        displayName: clearUser ? null : (displayName ?? this.displayName),
        loading: loading ?? this.loading,
        initializing: initializing ?? this.initializing,
        error: clearError ? null : (error ?? this.error),
        demoMode: demoMode ?? this.demoMode,
      );
}

class AuthNotifier extends Notifier<AuthState> {
  StreamSubscription<sb.AuthState>? _sub;

  @override
  AuthState build() {
    ref.onDispose(() => _sub?.cancel());

    // Without Supabase configured, auto-enter demo mode so the shell is
    // immediately previewable. The login screen is still reachable via /auth/login.
    if (!SupabaseService.isInitialized) {
      return const AuthState(
        demoMode: true,
        displayName: 'Demo User',
        role: UserRole.producer,
      );
    }

    final client = SupabaseService.client;
    _sub = client.auth.onAuthStateChange.listen((data) {
      final session = data.session;
      if (session != null) {
        _fetchUserProfile(session.user);
      } else {
        state = const AuthState();
      }
    });

    final current = client.auth.currentUser;
    if (current != null) {
      Future.microtask(() => _fetchUserProfile(current));
      return const AuthState(initializing: true);
    }
    return const AuthState();
  }

  Future<void> _fetchUserProfile(sb.User user) async {
    try {
      final profile = await SupabaseService.client
          .from('users')
          .select('name, role, dept_id, departments(code)')
          .eq('id', user.id)
          .maybeSingle();

      if (profile == null) {
        state = AuthState(
          user: user,
          displayName: user.email ?? user.phone,
          error: 'Profile not found in users table',
        );
        return;
      }

      final dept = profile['departments'] as Map<String, dynamic>?;
      state = AuthState(
        user: user,
        displayName: (profile['name'] as String?) ?? user.email ?? user.phone,
        role: UserRole.fromString(profile['role'] as String?),
        deptCode: dept?['code'] as String?,
      );
    } catch (e) {
      state = AuthState(
        user: user,
        displayName: user.email ?? user.phone,
        error: e.toString(),
      );
    }
  }

  Future<void> signInWithGoogle() async {
    if (!SupabaseService.isInitialized) {
      enterDemoMode();
      return;
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      await SupabaseService.client.auth.signInWithOAuth(sb.OAuthProvider.google);
      // onAuthStateChange will update state on redirect back.
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> signInWithPhone(String phone) async {
    if (!SupabaseService.isInitialized) {
      enterDemoMode();
      return;
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      await SupabaseService.client.auth.signInWithOtp(phone: phone);
      state = state.copyWith(loading: false);
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> verifyOtp(String phone, String token) async {
    if (!SupabaseService.isInitialized) {
      enterDemoMode();
      return;
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      await SupabaseService.client.auth.verifyOTP(
        type: sb.OtpType.sms,
        phone: phone,
        token: token,
      );
      // onAuthStateChange handles the rest.
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> signOut() async {
    if (SupabaseService.isInitialized) {
      await SupabaseService.client.auth.signOut();
    }
    state = const AuthState();
  }

  /// Skip auth and proceed into the shell with a synthetic session.
  /// Used when Supabase env isn't configured (local previewing of UI).
  void enterDemoMode() {
    state = const AuthState(
      demoMode: true,
      displayName: 'Demo User',
      role: UserRole.producer,
    );
  }
}

final authNotifierProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
