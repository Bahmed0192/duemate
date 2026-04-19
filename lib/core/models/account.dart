
class Account {
  final String id;
  final String userId;
  final String name;
  final double amountDue;
  final DateTime dueDate;
  final String status;
  final int followUpCount;
  final String phone;
  final String email;
  final DateTime? lastContactedAt;

  Account({
    required this.id,
    required this.userId,
    required this.name,
    required this.amountDue,
    required this.dueDate,
    required this.status,
    required this.followUpCount,
    required this.phone,
    required this.email,
    this.lastContactedAt,
  });

  factory Account.fromMap(Map<String, dynamic> map, String id) {
    return Account(
      id: id,
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      amountDue: (map['amountDue'] ?? 0).toDouble(),
      dueDate: DateTime.parse(map['dueDate']),
      status: map['status'] ?? 'overdue',
      followUpCount: map['followUpCount'] ?? 0,
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      lastContactedAt: map['lastContactedAt'] != null 
          ? DateTime.parse(map['lastContactedAt']) 
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'amountDue': amountDue,
      'dueDate': dueDate.toIso8601String(),
      'status': status,
      'followUpCount': followUpCount,
      'phone': phone,
      'email': email,
      'lastContactedAt': lastContactedAt?.toIso8601String(),
    };
  }

  int get daysOverdue {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    if (today.isBefore(due)) return 0;
    return today.difference(due).inDays;
  }

  double get priorityScore {
    // (daysOverdue × 0.6) + (amountDue / 10000 × 0.3) + (followUpCount × 0.5)
    return (daysOverdue * 0.6) + (amountDue / 10000 * 0.3) + (followUpCount * 0.5);
  }
}
