import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/account.dart';
import '../models/followup.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream of users accounts
  Stream<List<Account>> accountsStream(String uid) {
    return _db.collection('accounts')
      .where('userId', isEqualTo: uid)
      .snapshots()
      .map((snapshot) {
        return snapshot.docs.map((doc) => Account.fromMap(doc.data(), doc.id)).toList();
    });
  }

  // Get single account
  Future<Account?> getAccount(String id) async {
    final doc = await _db.collection('accounts').doc(id).get();
    if (doc.exists) {
      return Account.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // Add new account
  Future<void> addAccount(Account account) async {
    await _db.collection('accounts').doc(account.id).set(account.toMap());
  }

  // Add follow-up manually
  Future<void> addFollowUp(FollowUp followUp, Account targetAccount) async {
    // 1. Add followup
    await _db.collection('followups').doc(followUp.id).set(followUp.toMap());
    
    // 2. Update account status
    await _db.collection('accounts').doc(targetAccount.id).update({
      'followUpCount': targetAccount.followUpCount + 1,
      'lastContactedAt': followUp.sentAt.toIso8601String(),
    });
  }

  // Get followups for account
  Stream<List<FollowUp>> accountFollowUpsStream(String accountId) {
    return _db
        .collection('followups')
        .where('accountId', isEqualTo: accountId)
        .orderBy('sentAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => FollowUp.fromMap(doc.data(), doc.id)).toList();
    });
  }

  // Seeding
  Future<void> seedData(String uid) async {
    final seedAccounts = [
      {'name': 'Bilal Imports', 'amountDue': 200000.0, 'daysOverdue': 90},
      {'name': 'Malik & Sons', 'amountDue': 120000.0, 'daysOverdue': 62},
      {'name': 'Khan Traders', 'amountDue': 85000.0, 'daysOverdue': 47},
      {'name': 'Hamza Retail', 'amountDue': 67000.0, 'daysOverdue': 35},
      {'name': 'Tariq Supplies', 'amountDue': 54000.0, 'daysOverdue': 28},
      {'name': 'Farooq Trading', 'amountDue': 43000.0, 'daysOverdue': 19},
      {'name': 'Ali Enterprises', 'amountDue': 32000.0, 'daysOverdue': 31},
      {'name': 'Zafar & Co', 'amountDue': 28000.0, 'daysOverdue': 22},
      {'name': 'Riaz Corporation', 'amountDue': 15000.0, 'daysOverdue': 12},
      {'name': 'Usman Goods', 'amountDue': 9000.0, 'daysOverdue': 8},
    ];

    final batch = _db.batch();

    for (var acc in seedAccounts) {
      final docRef = _db.collection('accounts').doc();
      final daysOverdue = acc['daysOverdue'] as int;
      final dueDate = DateTime.now().subtract(Duration(days: daysOverdue));
      
      final data = {
        'userId': uid,
        'name': acc['name'],
        'amountDue': acc['amountDue'],
        'dueDate': dueDate.toIso8601String(),
        'status': 'overdue',
        'followUpCount': 0,
        'phone': '+920000000000',
        'email': 'contact@client.com',
        'lastContactedAt': null,
      };
      batch.set(docRef, data);
    }

    await batch.commit();
  }
}
