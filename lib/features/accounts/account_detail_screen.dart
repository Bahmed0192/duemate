import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/models/account.dart';
import '../../core/models/followup.dart';
import '../../core/providers/providers.dart';
import '../../core/utils/date_suggester.dart';
import '../../core/theme/app_theme.dart';

class AccountDetailScreen extends ConsumerWidget {
  final String accountId;
  final Account? account;

  const AccountDetailScreen(
      {super.key, required this.accountId, this.account});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (account == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Account Details')),
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: AppTheme.textMuted),
              SizedBox(height: 12),
              Text('Account not found'),
            ],
          ),
        ),
      );
    }

    final suggestedDate =
        DateSuggester.suggestNextFollowUp(account!.daysOverdue);
    final dateFmt = DateFormat('MMMM dd, yyyy');
    final currencyFmt =
        NumberFormat.currency(symbol: 'PKR ', decimalDigits: 0);

    final Color urgencyColor = account!.daysOverdue > 30
        ? AppTheme.danger
        : account!.daysOverdue >= 14
            ? AppTheme.warning
            : AppTheme.success;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Collapsible AppBar / Hero ──────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            stretch: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              onPressed: () => context.go('/accounts'),
            ),
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Gradient background
                  const DecoratedBox(
                      decoration:
                          BoxDecoration(gradient: AppTheme.heroGradient)),
                  // Decorative circle
                  Positioned(
                    top: -30,
                    right: -40,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.07),
                      ),
                    ),
                  ),
                  // Content
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 56, 24, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.4),
                                      width: 2),
                                ),
                                child: Center(
                                  child: Text(
                                    account!.name.isNotEmpty
                                        ? account!.name[0].toUpperCase()
                                        : '?',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      account!.name,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: urgencyColor
                                            .withValues(alpha: 0.25),
                                        borderRadius:
                                            BorderRadius.circular(100),
                                        border: Border.all(
                                            color: urgencyColor
                                                .withValues(alpha: 0.5)),
                                      ),
                                      child: Text(
                                        'Score: ${account!.priorityScore.toStringAsFixed(1)}',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Body Content ────────────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Metrics Row ──────────────────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        label: 'Amount Due',
                        value: currencyFmt.format(account!.amountDue),
                        icon: Icons.monetization_on_rounded,
                        iconColor: AppTheme.danger,
                        valueColor: AppTheme.danger,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatTile(
                        label: 'Days Overdue',
                        value: '${account!.daysOverdue} days',
                        icon: Icons.schedule_rounded,
                        iconColor: urgencyColor,
                        valueColor: urgencyColor,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        label: 'Priority Score',
                        value: account!.priorityScore.toStringAsFixed(1),
                        icon: Icons.trending_up_rounded,
                        iconColor: AppTheme.primary,
                        valueColor: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatTile(
                        label: 'Follow-ups',
                        value: '${account!.followUpCount}',
                        icon: Icons.phone_callback_rounded,
                        iconColor: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // ── Contact Details ──────────────────────────────────────────────
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Contact Information',
                        style:
                            Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 16),
                      _ContactRow(
                        icon: Icons.phone_outlined,
                        label: 'Phone',
                        value: account!.phone,
                        color: AppTheme.success,
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Divider(height: 1),
                      ),
                      _ContactRow(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: account!.email,
                        color: AppTheme.primary,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                              // ── AI Follow-up Date ────────────────────────────────────────────
                AppCard(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primary.withValues(alpha: 0.07),
                      AppTheme.accent.withValues(alpha: 0.12),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shadow: [],
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.auto_awesome_rounded,
                            color: AppTheme.primary),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AI Suggested Follow-up',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              dateFmt.format(suggestedDate),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(color: AppTheme.primary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ── Follow-up History ────────────────────────────────────────
                _FollowUpHistory(accountId: accountId),
              ]),
            ),
          ),
        ],
      ),

      // ── CTA Button ────────────────────────────────────────────────────────────
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: PrimaryButton(
            icon: Icons.auto_awesome_rounded,
            label: 'Generate Follow-up Message',
            onPressed: () =>
                context.go('/accounts/$accountId/message', extra: account),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: tt.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
              const SizedBox(height: 1),
              Text(value, style: tt.titleMedium),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Follow-up History ─────────────────────────────────────────────────────────

class _FollowUpHistory extends ConsumerWidget {
  final String accountId;
  const _FollowUpHistory({required this.accountId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final followUpsAsync = ref.watch(accountFollowUpsProvider(accountId));
    final tt = Theme.of(context).textTheme;

    return followUpsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => const SizedBox.shrink(),
      data: (followUps) {
        if (followUps.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: AppTheme.radiusLg,
              border: Border.all(color: AppTheme.divider),
            ),
            child: Row(
              children: [
                Icon(Icons.history_rounded, color: AppTheme.textMuted, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('No follow-ups yet', style: tt.titleMedium),
                      Text('Messages logged here will appear in real time.',
                          style: tt.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Follow-up History (${followUps.length})', style: tt.headlineMedium),
            const SizedBox(height: 12),
            ...followUps.map((fu) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _FollowUpTile(followUp: fu),
            )),
          ],
        );
      },
    );
  }
}

class _FollowUpTile extends StatelessWidget {
  final FollowUp followUp;
  const _FollowUpTile({required this.followUp});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final dateFmt = DateFormat('MMM dd, yyyy · hh:mm a');

    final bool isWhatsApp = followUp.channel == 'WhatsApp';
    final Color channelColor = isWhatsApp ? AppTheme.success : AppTheme.primary;
    final IconData channelIcon =
        isWhatsApp ? Icons.chat_bubble_outline_rounded : Icons.copy_all_rounded;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppTheme.radiusLg,
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Channel badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: channelColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(channelIcon, size: 12, color: channelColor),
                    const SizedBox(width: 5),
                    Text(
                      followUp.channel,
                      style: TextStyle(
                        color: channelColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                dateFmt.format(followUp.sentAt),
                style: tt.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            followUp.message,
            style: tt.bodyMedium,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          if (followUp.outcome != 'pending') ...[
            const SizedBox(height: 8),
            Text(
              'Status: ${followUp.outcome}',
              style: tt.bodySmall?.copyWith(
                color: followUp.outcome == 'sent' ? AppTheme.success : AppTheme.warning,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
