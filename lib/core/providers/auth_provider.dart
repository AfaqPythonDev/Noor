import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthState {
  final bool isGuest;
  final bool isInitialized;
  final User? user;

  const AuthState({
    required this.isGuest,
    required this.isInitialized,
    this.user,
  });

  AuthState copyWith({
    bool? isGuest,
    bool? isInitialized,
    User? user,
  }) {
    return AuthState(
      isGuest: isGuest ?? this.isGuest,
      isInitialized: isInitialized ?? this.isInitialized,
      user: user ?? this.user,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier()
      : super(const AuthState(
          isGuest: true,
          isInitialized: false,
          user: null,
        )) {
    _initFirebase();
  }

  Future<void> _initFirebase() async {
    try {
      await Firebase.initializeApp();
      FirebaseAuth.instance.authStateChanges().listen((user) {
        if (user != null) {
          state = AuthState(isGuest: false, isInitialized: true, user: user);
        } else {
          state = state.copyWith(isInitialized: true);
        }
      });
    } catch (e) {
      // Offline fallback - app runs without Firebase connection
      print('Firebase Init Skipped/Offline Mode Active: $e');
      state = state.copyWith(isInitialized: true, isGuest: true);
    }
  }

  void continueAsGuest() {
    state = state.copyWith(isGuest: true);
  }

  Future<void> signInWithEmail(String email, String password) async {
    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      state = AuthState(isGuest: false, isInitialized: true, user: credential.user);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signUpWithEmail(String email, String password, String name) async {
    try {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await credential.user?.updateDisplayName(name);
      state = AuthState(isGuest: false, isInitialized: true, user: credential.user);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    state = const AuthState(isGuest: true, isInitialized: true, user: null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
