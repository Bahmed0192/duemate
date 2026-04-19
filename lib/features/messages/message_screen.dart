import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/models/account.dart';
import '../../core/theme/app_theme.dart';
import 'message_viewmodel.dart';

class MessageScreen extends ConsumerStatefulWidget {
  final Account account;
  const MessageScreen({super.key, required this.account});

  @override
  ConsumerState<MessageScreen> createState() => _MessageScreenState();
}

class _MessageScreenState extends ConsumerState<MessageScreen> {
  static const tones = ['Polite', 'Firm', 'Urgent'];
  static const channels = ['SMS', 'WhatsApp', 'Email'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(messageViewModelProvider.notifier)
          .generateMessage(widget.account);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(messageViewModelProvider);
    final notifier = ref.read(messageViewModelProvider.notifier);
    final size = MediaQuery.of(context).size;
    final hPad = size.width > 600 ? 28.0 : 20.0;

    ref.listen<MessageState>(messageViewModelProvider, (previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 18),
                const SizedBox(width: 10),
                Expanded(child: Text(next.errorMessage!)),
              ],
            ),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
      if (next.isSaved && !(previous?.isSaved ?? false)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Follow-up logged!')),
        );
        context.go('/');
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('AI Reminder'),
            Text(
              widget.account.name,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.white70),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () =>
              context.go('/accounts/${widget.account.id}', extra: widget.account),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Tone & Channel selectors ──────────────────────────────────────
              _SegmentedRow(
                label: 'Tone',
                options: tones,
                selected: state.selectedTone,
                onSelect: (v) => notifier.setTone(v, account: widget.account),
              ),
              const SizedBox(height: 12),
              _SegmentedRow(
                label: 'Channel',
                options: channels,
                selected: state.selectedChannel,
                onSelect: (v) => notifier.setChannel(v, account: widget.account),
              ),

              const SizedBox(height: 16),

              // ── Regenerate ───────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Generated Message',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  _RegenerateButton(
                    isLoading: state.isGenerating,
                    onTap: () => notifier.generateMessage(widget.account),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // ── Message Box ──────────────────────────────────────────────────
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: AppTheme.radiusXl,
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: ClipRRect(
                    borderRadius: AppTheme.radiusXl,
                    child: state.isGenerating
                        ? _buildShimmer()
                        : _buildMessageContent(context, state.generatedMessage),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ── Action Buttons ───────────────────────────────────────────────
              PrimaryButton(
                icon: state.selectedChannel == 'WhatsApp'
                    ? Icons.send_rounded
                    : Icons.copy_all_rounded,
                label: state.selectedChannel == 'WhatsApp'
                    ? 'Send via WhatsApp'
                    : 'Copy & Log Follow-up',
                backgroundColor: state.selectedChannel == 'WhatsApp'
                    ? AppTheme.success
                    : null,
                isLoading: state.isGenerating || state.isSending,
                onPressed:
                    (state.isGenerating || state.isSending || state.generatedMessage == null)
                        ? null
                        : () => _copyAndLog(state, notifier),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageContent(BuildContext context, String? message) {
    if (message == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome_rounded,
                size: 40, color: AppTheme.textMuted),
            const SizedBox(height: 12),
            Text(
              'Message will appear here',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium,
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }

  Widget _buildShimmer() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade200,
        highlightColor: Colors.grey.shade50,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < 7; i++) ...[
              Container(
                height: 14,
                width: i == 6
                    ? 140
                    : i == 3
                        ? double.infinity * 0.75
                        : double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _copyAndLog(
      MessageState state, MessageViewModel notifier) async {
    await Clipboard.setData(ClipboardData(text: state.generatedMessage!));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('📋 Copied to clipboard')),
    );
    notifier.logFollowUp(widget.account);
  }
}

// ── Segmented Option Row ──────────────────────────────────────────────────────

class _SegmentedRow extends StatelessWidget {
  final String label;
  final List<String> options;
  final String selected;
  final void Function(String) onSelect;

  const _SegmentedRow({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 62,
          child: Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          child: Container(
            height: 38,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppTheme.divider.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: options.map((opt) {
                final isSelected = opt == selected;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onSelect(opt),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color:
                            isSelected ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : [],
                      ),
                      child: Center(
                        child: Text(
                          opt,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? AppTheme.primary
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Regenerate Button ─────────────────────────────────────────────────────────

class _RegenerateButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onTap;

  const _RegenerateButton({required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            isLoading
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppTheme.primary,
                    ),
                  )
                : const Icon(Icons.refresh_rounded,
                    size: 16, color: AppTheme.primary),
            const SizedBox(width: 6),
            Text(
              'Regenerate',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
