import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../services/gemini_service.dart';
import '../services/whatsapp_service.dart';
import '../models/account.dart';
import '../models/followup.dart';

// Services
final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final firestoreServiceProvider = Provider<FirestoreService>((ref) => FirestoreService());
final geminiServiceProvider = Provider<GeminiService>((ref) => GeminiService());
final whatsappServiceProvider = Provider<WhatsAppService>((ref) => WhatsAppService());

// Auth State
final authStateProvider = StreamProvider((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// Accounts Stream
final accountsStreamProvider = StreamProvider<List<Account>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return const Stream.empty();
  return ref.watch(firestoreServiceProvider).accountsStream(user.uid);
});

// Sorted Accounts
final sortedAccountsProvider = Provider<List<Account>>((ref) {
  final accountsAsyncResult = ref.watch(accountsStreamProvider);
  
  return accountsAsyncResult.maybeWhen(
    data: (accounts) {
      final sortedList = List<Account>.from(accounts);
      // Sort by priorityScore descending
      sortedList.sort((a, b) => b.priorityScore.compareTo(a.priorityScore));
      return sortedList;
    },
    orElse: () => [],
  );
});

// FollowUps Stream for a specific account
final accountFollowUpsProvider = StreamProvider.family<List<FollowUp>, String>((ref, accountId) {
  return ref.watch(firestoreServiceProvider).accountFollowUpsStream(accountId);
});
