import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/providers.dart';

// ─── State ───────────────────────────────────────────────────────────────────

class LoginState {
  final bool isLoading;
  final String? errorMessage;
  final bool isSuccess;

  const LoginState({
    this.isLoading = false,
    this.errorMessage,
    this.isSuccess = false,
  });

  LoginState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool? isSuccess,
  }) {
    return LoginState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

// ─── ViewModel ───────────────────────────────────────────────────────────────

class LoginViewModel extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  Future<void> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      state = state.copyWith(errorMessage: 'Email and password cannot be empty.');
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      await ref.read(authServiceProvider).signIn(
            email.trim(),
            password.trim(),
          );

      state = state.copyWith(isLoading: false, isSuccess: true);
    } catch (e) {
      // Firebase throws FirebaseAuthException which toStrings to a readable format
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

// ─── Provider ────────────────────────────────────────────────────────────────

final loginViewModelProvider =
    NotifierProvider<LoginViewModel, LoginState>(LoginViewModel.new);
