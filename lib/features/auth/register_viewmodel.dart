import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/providers.dart';

// ─── State ───────────────────────────────────────────────────────────────────

class RegisterState {
  final bool isLoading;
  final String? errorMessage;
  final bool isSuccess;

  const RegisterState({
    this.isLoading = false,
    this.errorMessage,
    this.isSuccess = false,
  });

  RegisterState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool? isSuccess,
  }) {
    return RegisterState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

// ─── ViewModel ───────────────────────────────────────────────────────────────

class RegisterViewModel extends Notifier<RegisterState> {
  @override
  RegisterState build() => const RegisterState();

  Future<void> register(String email, String password, String confirmPassword) async {
    if (email.isEmpty || password.isEmpty) {
      state = state.copyWith(errorMessage: 'Email and password cannot be empty.');
      return;
    }

    if (password != confirmPassword) {
      state = state.copyWith(errorMessage: 'Passwords do not match.');
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      await ref.read(authServiceProvider).signUp(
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

final registerViewModelProvider =
    NotifierProvider<RegisterViewModel, RegisterState>(RegisterViewModel.new);
