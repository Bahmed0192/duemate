import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/account.dart';
import '../../core/providers/providers.dart';

class DashboardState {
  final List<Account> overdueAccounts;
  final double totalOverdueAmount;
  final bool isLoading;
  final String? error;

  DashboardState({
    required this.overdueAccounts,
    required this.totalOverdueAmount,
    this.isLoading = false,
    this.error,
  });

  factory DashboardState.loading() => DashboardState(overdueAccounts: [], totalOverdueAmount: 0, isLoading: true);
  factory DashboardState.error(String err) => DashboardState(overdueAccounts: [], totalOverdueAmount: 0, error: err);
}

final dashboardViewModelProvider = Provider<DashboardState>((ref) {
  final accountsAsyncVal = ref.watch(accountsStreamProvider);

  return accountsAsyncVal.when(
    data: (accounts) {
      final overdueAccounts = accounts.where((a) => a.daysOverdue > 0).toList();
      final totalOverdueAmount = overdueAccounts.fold(0.0, (sum, a) => sum + a.amountDue);
      return DashboardState(
        overdueAccounts: overdueAccounts,
        totalOverdueAmount: totalOverdueAmount,
        isLoading: false,
      );
    },
    loading: () => DashboardState.loading(),
    error: (error, stack) => DashboardState.error(error.toString()),
  );
});
