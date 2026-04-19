import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/login_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/accounts/accounts_list_screen.dart';
import '../../features/accounts/account_detail_screen.dart';
import '../../features/messages/message_screen.dart';
import '../providers/providers.dart';
import '../models/account.dart';

import '../../features/accounts/add_account_screen.dart';
import '../../features/auth/register_screen.dart';

// ── Custom Transitions ────────────────────────────────────────────────────────

/// Slide from right (forward navigation)
CustomTransitionPage<void> _slideRight(BuildContext ctx, GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final tween = Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
          .chain(CurveTween(curve: Curves.easeOutCubic));
      final reverseTween = Tween(begin: Offset.zero, end: const Offset(-0.15, 0.0))
          .chain(CurveTween(curve: Curves.easeInCubic));
      return SlideTransition(
        position: animation.drive(tween),
        child: SlideTransition(
          position: secondaryAnimation.drive(reverseTween),
          child: child,
        ),
      );
    },
  );
}

/// Slide from bottom (modal feel)
CustomTransitionPage<void> _slideBottom(BuildContext ctx, GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (context, animation, _, child) {
      final tween = Tween(begin: const Offset(0.0, 1.0), end: Offset.zero)
          .chain(CurveTween(curve: Curves.easeOutCubic));
      return SlideTransition(
        position: animation.drive(tween),
        child: child,
      );
    },
  );
}

/// Fade (used for root / login transitions)
CustomTransitionPage<void> _fade(BuildContext ctx, GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 350),
    transitionsBuilder: (context, animation, _, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      );
    },
  );
}

// ── Router ────────────────────────────────────────────────────────────────────

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isAuthenticated = authState.value != null;
      final isLoggingIn = state.uri.toString() == '/login';
      final isRegistering = state.uri.toString() == '/register';

      if (!isAuthenticated && !isLoggingIn && !isRegistering) return '/login';
      if (isAuthenticated && (isLoggingIn || isRegistering)) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        pageBuilder: (ctx, state) => _fade(ctx, state, const LoginScreen()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (ctx, state) => _slideRight(ctx, state, const RegisterScreen()),
      ),
      GoRoute(
        path: '/',
        pageBuilder: (ctx, state) => _fade(ctx, state, const DashboardScreen()),
        routes: [
          GoRoute(
            path: 'add_account',
            pageBuilder: (ctx, state) =>
                _slideBottom(ctx, state, const AddAccountScreen()),
          ),
          GoRoute(
            path: 'accounts',
            pageBuilder: (ctx, state) =>
                _slideRight(ctx, state, const AccountsListScreen()),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (ctx, state) {
                  final id = state.pathParameters['id']!;
                  final account = state.extra as Account?;
                  return _slideRight(
                    ctx,
                    state,
                    AccountDetailScreen(accountId: id, account: account),
                  );
                },
                routes: [
                  GoRoute(
                    path: 'message',
                    pageBuilder: (ctx, state) {
                      final account = state.extra as Account;
                      return _slideRight(ctx, state, MessageScreen(account: account));
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
