class FollowUp {
  final String id;
  final String userId;
  final String accountId;
  final String message;
  final String channel;
  final DateTime sentAt;
  final String outcome;

  FollowUp({
    required this.id,
    required this.userId,
    required this.accountId,
    required this.message,
    required this.channel,
    required this.sentAt,
    required this.outcome,
  });

  factory FollowUp.fromMap(Map<String, dynamic> map, String id) {
    return FollowUp(
      id: id,
      userId: map['userId'] ?? '',
      accountId: map['accountId'] ?? '',
      message: map['message'] ?? '',
      channel: map['channel'] ?? 'Copy',
      sentAt: DateTime.parse(map['sentAt']),
      outcome: map['outcome'] ?? 'pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'accountId': accountId,
      'message': message,
      'channel': channel,
      'sentAt': sentAt.toIso8601String(),
      'outcome': outcome,
    };
  }
}
