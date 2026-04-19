import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'dashboard_viewmodel.dart';
import '../../core/providers/providers.dart';
import '../../core/theme/app_theme.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardViewModelProvider);
    final currencyFmt =
        NumberFormat.currency(symbol: 'PKR ', decimalDigits: 0);

    return Scaffold(
      appBar: _buildAppBar(context, ref),
      body: state.isLoading
          ? const _DashboardSkeleton()
          : state.error != null
              ? _buildError(context, state.error!)
              : _buildBody(context, ref, state, currencyFmt),
    );
  }

  AppBar _buildAppBar(BuildContext context, WidgetRef ref) {
    return AppBar(
      title: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.account_balance_wallet_rounded,
              size: 18,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          const Text('DueMate'),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'logout') {
                await ref.read(authServiceProvider).signOut();
                if (context.mounted) context.go('/login');
              }
            },
            offset: const Offset(0, 48),
            shape:
                const RoundedRectangleBorder(borderRadius: AppTheme.radiusMd),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: Colors.white.withValues(alpha: 0.25)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.person_outline_rounded,
                      size: 16, color: Colors.white),
                  const SizedBox(width: 6),
                  Text(
                    'Account',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                  ),
                ],
              ),
            ),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout_rounded,
                        size: 18, color: AppTheme.danger),
                    const SizedBox(width: 10),
                    Text('Sign out',
                        style: TextStyle(color: AppTheme.danger)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildError(BuildContext context, String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppTheme.dangerLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.cloud_off_rounded,
                  size: 36, color: AppTheme.danger),
            ),
            const SizedBox(height: 20),
            Text('Connection failed',
                style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 8),
            Text(error,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    DashboardState state,
    NumberFormat currencyFmt,
  ) {
    final tt = Theme.of(context).textTheme;
    final size = MediaQuery.of(context).size;
    final hPad = size.width > 600 ? 28.0 : 20.0;

    // Compute stats
    final avgDays = state.overdueAccounts.isEmpty
        ? 0
        : (state.overdueAccounts
                    .map((a) => a.daysOverdue)
                    .reduce((a, b) => a + b) /
                state.overdueAccounts.length)
            .round();
    final criticalCount =
        state.overdueAccounts.where((a) => a.daysOverdue > 30).length;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Hero Balance Card ────────────────────────────────────────────
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
            gradient: AppTheme.heroGradient,
            shadow: AppTheme.primaryShadow,
            borderRadius: AppTheme.radiusXxl,
            child: Column(
              children: [
                Text(
                  'Total Outstanding',
                  style: tt.bodyMedium
                      ?.copyWith(color: Colors.white70, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    currencyFmt.format(state.totalOverdueAmount),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _HeroBadge(
                      icon: Icons.warning_amber_rounded,
                      label:
                          '${state.overdueAccounts.length} Overdue',
                      iconColor: Colors.amber,
                    ),
                    const SizedBox(width: 10),
                    _HeroBadge(
                      icon: Icons.local_fire_department_rounded,
                      label: '$criticalCount Critical',
                      iconColor: Colors.redAccent.shade100,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── Stats Row ────────────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Total Accounts',
                  value: '${state.overdueAccounts.length}',
                  icon: Icons.people_outline_rounded,
                  iconColor: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Avg Days Overdue',
                  value: state.overdueAccounts.isEmpty ? '–' : '$avgDays d',
                  icon: Icons.schedule_rounded,
                  iconColor: AppTheme.warning,
                  valueColor: AppTheme.warning,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ── Quick Actions ─────────────────────────────────────────────────
          Text('Quick Actions', style: tt.headlineMedium),
          const SizedBox(height: 14),

          _ActionTile(
            icon: Icons.leaderboard_rounded,
            title: 'Prioritized Accounts',
            subtitle: 'View clients ranked by urgency & score',
            color: AppTheme.primary,
            badge: state.overdueAccounts.isEmpty
                ? null
                : '${state.overdueAccounts.length}',
            onTap: () => context.go('/accounts'),
          ),
          const SizedBox(height: 12),
          _ActionTile(
            icon: Icons.dataset_rounded,
            title: 'Seed Test Data',
            subtitle: 'Load sample accounts into Firebase',
            color: AppTheme.success,
            onTap: () async {
              final user = ref.read(authStateProvider).value;
              if (user != null) {
                await ref.read(firestoreServiceProvider).seedData(user.uid);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Test data seeded successfully!'),
                    ),
                  );
                }
              }
            },
          ),

          const SizedBox(height: 32),

          // ── Top overdue preview ───────────────────────────────────────────
          if (state.overdueAccounts.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Most Urgent', style: tt.headlineMedium),
                TextButton(
                  onPressed: () => context.go('/accounts'),
                  child: const Text('See all'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...state.overdueAccounts
                .take(3)
                .map((account) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _MiniAccountRow(
                        account: account,
                        currencyFmt: currencyFmt,
                        onTap: () => context.go(
                            '/accounts/${account.id}',
                            extra: account),
                      ),
                    )),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _HeroBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;

  const _HeroBadge(
      {required this.icon, required this.label, required this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(100),
        border:
            Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final String? badge;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Material(
      color: Colors.white,
      borderRadius: AppTheme.radiusLg,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppTheme.radiusLg,
        splashColor: color.withValues(alpha: 0.05),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: AppTheme.radiusLg,
            boxShadow: AppTheme.cardShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: tt.titleLarge),
                    const SizedBox(height: 2),
                    Text(subtitle, style: tt.bodySmall),
                  ],
                ),
              ),
              if (badge != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    badge!,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 16, color: AppTheme.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniAccountRow extends StatelessWidget {
  final dynamic account;
  final NumberFormat currencyFmt;
  final VoidCallback onTap;

  const _MiniAccountRow(
      {required this.account,
      required this.currencyFmt,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final Color urgencyColor = account.daysOverdue > 30
        ? AppTheme.danger
        : account.daysOverdue >= 14
            ? AppTheme.warning
            : AppTheme.success;

    return Material(
      color: Colors.white,
      borderRadius: AppTheme.radiusMd,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppTheme.radiusMd,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: AppTheme.radiusMd,
            boxShadow: AppTheme.cardShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: urgencyColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    account.name.isNotEmpty
                        ? account.name[0].toUpperCase()
                        : '?',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: urgencyColor,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(account.name,
                        style: tt.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    Text(currencyFmt.format(account.amountDue),
                        style: tt.bodySmall?.copyWith(
                            color: AppTheme.danger,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              StatusBadge(daysOverdue: account.daysOverdue),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_ios_rounded,
                  size: 13, color: AppTheme.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Skeleton Loading ──────────────────────────────────────────────────────────

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final hPad = size.width > 600 ? 28.0 : 20.0;

    return Shimmer.fromColors(
      baseColor: const Color(0xFFE8EAF6),
      highlightColor: const Color(0xFFF5F5F5),
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero card skeleton
            _SkeletonBox(height: 180, borderRadius: 28),
            const SizedBox(height: 20),
            // Stats row
            Row(
              children: [
                Expanded(child: _SkeletonBox(height: 90, borderRadius: 16)),
                const SizedBox(width: 12),
                Expanded(child: _SkeletonBox(height: 90, borderRadius: 16)),
              ],
            ),
            const SizedBox(height: 24),
            // Section header
            _SkeletonBox(height: 20, width: 130, borderRadius: 6),
            const SizedBox(height: 14),
            // Action tiles
            _SkeletonBox(height: 80, borderRadius: 16),
            const SizedBox(height: 12),
            _SkeletonBox(height: 80, borderRadius: 16),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final double height;
  final double? width;
  final double borderRadius;

  const _SkeletonBox(
      {required this.height, this.width, required this.borderRadius});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}
