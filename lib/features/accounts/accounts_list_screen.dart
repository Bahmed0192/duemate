import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/providers/providers.dart';
import '../../core/theme/app_theme.dart';

// ── Local search + filter providers ──────────────────────────────────────────────────────
class _SearchNotifier extends Notifier<String> {
  @override
  String build() => '';
  void update(String v) => state = v;
}

class _FilterNotifier extends Notifier<String> {
  @override
  String build() => 'All';
  void update(String v) => state = v;
}

final _searchQueryProvider =
    NotifierProvider<_SearchNotifier, String>(_SearchNotifier.new);
final _filterProvider =
    NotifierProvider<_FilterNotifier, String>(_FilterNotifier.new);

class AccountsListScreen extends ConsumerWidget {
  const AccountsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allAccounts = ref.watch(sortedAccountsProvider);
    final query = ref.watch(_searchQueryProvider).toLowerCase();
    final filter = ref.watch(_filterProvider);

    // Apply search + filter
    final accounts = allAccounts.where((a) {
      final matchesSearch = query.isEmpty ||
          a.name.toLowerCase().contains(query) ||
          a.phone.contains(query);
      final matchesFilter = filter == 'All' ||
          (filter == 'Critical' && a.daysOverdue > 30) ||
          (filter == 'At Risk' && a.daysOverdue >= 14 && a.daysOverdue <= 30) ||
          (filter == 'Mild' && a.daysOverdue < 14);
      return matchesSearch && matchesFilter;
    }).toList();

    final currencyFmt = NumberFormat.currency(symbol: 'PKR ', decimalDigits: 0);
    final size = MediaQuery.of(context).size;
    final hPad = size.width > 600 ? 28.0 : 16.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accounts'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.go('/'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add_account'),
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
      body: Column(
        children: [
          // ── Search + Filter bar ────────────────────────────────────────────
          _SearchFilterBar(hPad: hPad),

          // ── List ──────────────────────────────────────────────────────────
          Expanded(
            child: allAccounts.isEmpty
                ? _buildEmpty(context)
                : accounts.isEmpty
                    ? _buildNoResults(context)
                    : CustomScrollView(
                        slivers: [
                          SliverPadding(
                            padding:
                                EdgeInsets.fromLTRB(hPad, 12, hPad, 4),
                            sliver: SliverToBoxAdapter(
                              child: _buildListHeader(
                                  context, accounts.length, allAccounts.length),
                            ),
                          ),
                          SliverPadding(
                            padding:
                                EdgeInsets.fromLTRB(hPad, 0, hPad, 28),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final account = accounts[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: _AccountCard(
                                      account: account,
                                      rank: index + 1,
                                      currencyFmt: currencyFmt,
                                      onTap: () => context.go(
                                        '/accounts/${account.id}',
                                        extra: account,
                                      ),
                                    ),
                                  );
                                },
                                childCount: accounts.length,
                              ),
                            ),
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildListHeader(
      BuildContext context, int shown, int total) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              shown == total
                  ? '$total account${total == 1 ? '' : 's'} — ranked by urgency'
                  : '$shown of $total accounts',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child:
                  const Icon(Icons.inbox_rounded, size: 40, color: AppTheme.primary),
            ),
            const SizedBox(height: 20),
            Text('No accounts yet',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Seed some test data from the dashboard\nto get started.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResults(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 48, color: AppTheme.textMuted),
            const SizedBox(height: 16),
            Text('No matches found',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('Try a different name or filter.',
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

// ── Search + Filter Bar ───────────────────────────────────────────────────────

class _SearchFilterBar extends ConsumerWidget {
  final double hPad;
  const _SearchFilterBar({required this.hPad});

  static const _filters = ['All', 'Critical', 'At Risk', 'Mild'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(_filterProvider);

    return Container(
      color: AppTheme.primary,
      padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 14),
      child: Column(
        children: [
          // Search field
          TextField(
            onChanged: (v) =>
                ref.read(_searchQueryProvider.notifier).update(v),
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Search by name or phone…',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.55)),
              prefixIcon: Icon(Icons.search_rounded,
                  color: Colors.white.withValues(alpha: 0.7), size: 20),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.15),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
          const SizedBox(height: 10),
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _filters.map((f) {
                final selected = f == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () =>
                        ref.read(_filterProvider.notifier).update(f),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: selected
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        f,
                        style: TextStyle(
                          color: selected
                              ? AppTheme.primary
                              : Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Account Card ──────────────────────────────────────────────────────────────

class _AccountCard extends StatelessWidget {
  final dynamic account;
  final int rank;
  final NumberFormat currencyFmt;
  final VoidCallback onTap;

  const _AccountCard({
    required this.account,
    required this.rank,
    required this.currencyFmt,
    required this.onTap,
  });

  Color get _urgencyColor {
    if (account.daysOverdue > 30) return AppTheme.danger;
    if (account.daysOverdue >= 14) return AppTheme.warning;
    return AppTheme.success;
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Material(
      color: Colors.white,
      borderRadius: AppTheme.radiusLg,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppTheme.radiusLg,
        splashColor: AppTheme.primary.withValues(alpha: 0.05),
        highlightColor: AppTheme.primary.withValues(alpha: 0.03),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: AppTheme.radiusLg,
            boxShadow: AppTheme.cardShadow,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Rank avatar
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: const BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          account.name.isNotEmpty
                              ? account.name[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: -4,
                      left: -4,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: _urgencyColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Center(
                          child: Text(
                            '$rank',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(account.name,
                          style: tt.titleLarge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 3),
                      Text(
                        currencyFmt.format(account.amountDue),
                        style: tt.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.danger,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Icon(Icons.trending_up_rounded,
                              size: 12, color: AppTheme.textMuted),
                          const SizedBox(width: 3),
                          Text(
                            'Score ${account.priorityScore.toStringAsFixed(1)}',
                            style: tt.bodySmall
                                ?.copyWith(fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.phone_callback_rounded,
                              size: 12, color: AppTheme.textMuted),
                          const SizedBox(width: 3),
                          Text(
                            '${account.followUpCount} follow-up${account.followUpCount == 1 ? '' : 's'}',
                            style: tt.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Badge + chevron
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    StatusBadge(daysOverdue: account.daysOverdue),
                    const SizedBox(height: 8),
                    const Icon(Icons.arrow_forward_ios_rounded,
                        size: 14, color: AppTheme.textMuted),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
