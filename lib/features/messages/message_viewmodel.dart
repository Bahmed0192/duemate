import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/account.dart';
import '../../core/models/followup.dart';
import '../../core/providers/providers.dart';
import 'package:uuid/uuid.dart';

// ─── State ───────────────────────────────────────────────────────────────────

class MessageState {
  final String selectedTone;
  final String selectedChannel;
  final String? generatedMessage;
  final bool isGenerating;
  final bool isSending;
  final String? errorMessage;
  final bool isSaved;

  const MessageState({
    this.selectedTone = 'Polite',
    this.selectedChannel = 'SMS',
    this.generatedMessage,
    this.isGenerating = false,
    this.isSending = false,
    this.errorMessage,
    this.isSaved = false,
  });

  MessageState copyWith({
    String? selectedTone,
    String? selectedChannel,
    String? generatedMessage,
    bool? isGenerating,
    bool? isSending,
    String? errorMessage,
    bool? isSaved,
  }) {
    return MessageState(
      selectedTone: selectedTone ?? this.selectedTone,
      selectedChannel: selectedChannel ?? this.selectedChannel,
      generatedMessage: generatedMessage ?? this.generatedMessage,
      isGenerating: isGenerating ?? this.isGenerating,
      isSending: isSending ?? this.isSending,
      errorMessage: errorMessage,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}

// ─── ViewModel ───────────────────────────────────────────────────────────────

class MessageViewModel extends Notifier<MessageState> {
  @override
  MessageState build() => const MessageState();

  void setTone(String tone, {Account? account}) {
    state = state.copyWith(selectedTone: tone);
    if (account != null) generateMessage(account);
  }

  void setChannel(String channel, {Account? account}) {
    state = state.copyWith(selectedChannel: channel);
    if (account != null) generateMessage(account);
  }

  Future<void> generateMessage(Account account) async {
    state = state.copyWith(isGenerating: true, errorMessage: null, generatedMessage: null);

    try {
      final msg = await ref.read(geminiServiceProvider).generateReminderMessage(
            clientName: account.name,
            amountDue: account.amountDue,
            daysOverdue: account.daysOverdue,
            followUpCount: account.followUpCount,
            tone: state.selectedTone,
            channel: state.selectedChannel,
          );
      state = state.copyWith(isGenerating: false, generatedMessage: msg);
    } catch (e) {
      state = state.copyWith(isGenerating: false, errorMessage: e.toString());
    }
  }

  Future<void> logFollowUp(Account account) async {
    if (state.generatedMessage == null) return;

    state = state.copyWith(isSending: true, errorMessage: null);

    try {
      if (state.selectedChannel == 'WhatsApp') {
        if (account.phone.isEmpty) {
          throw Exception('Client phone number is missing.');
        }
        await ref.read(whatsappServiceProvider).sendTextMessage(
          toPhone: account.phone,
          messageBody: state.generatedMessage!,
        );
      }

      final followUp = FollowUp(
        id: const Uuid().v4(),
        userId: account.userId,
        accountId: account.id,
        message: state.generatedMessage!,
        channel: state.selectedChannel,
        sentAt: DateTime.now(),
        outcome: state.selectedChannel == 'WhatsApp' ? 'sent' : 'pending',
      );

      await ref.read(firestoreServiceProvider).addFollowUp(followUp, account);
      state = state.copyWith(isSaved: true, isSending: false);
    } catch (e) {
      state = state.copyWith(
          errorMessage: 'Failed to send/log follow-up: $e', isSending: false);
    }
  }
}

// ─── Provider ────────────────────────────────────────────────────────────────

final messageViewModelProvider =
    NotifierProvider<MessageViewModel, MessageState>(MessageViewModel.new);
