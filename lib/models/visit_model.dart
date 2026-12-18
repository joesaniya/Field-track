enum SyncStatus { pending, syncing, synced, failed }

enum VisitOutcome { successful, followUp, shopClosed, notInterested }

extension VisitOutcomeExtension on VisitOutcome {
  String get label {
    switch (this) {
      case VisitOutcome.successful:
        return 'Successful';

      case VisitOutcome.followUp:
        return 'Follow-up';

      case VisitOutcome.shopClosed:
        return 'Shop closed';

      case VisitOutcome.notInterested:
        return 'Not interested';
    }
  }
}

class Visit {
  final String id;
  final String shopName;
  final VisitOutcome outcome;
  final String note;
  final DateTime createdAt;
  final SyncStatus syncStatus;
  final int retryCount;
  final DateTime? nextRetryAt;
  final String? lastError;

  const Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.createdAt,
    this.syncStatus = SyncStatus.pending,
    this.retryCount = 0,
    this.nextRetryAt,
    this.lastError,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'shop_name': shopName,
      'outcome': outcome.name,
      'note': note,
      'created_at': createdAt.millisecondsSinceEpoch,
      'sync_status': syncStatus.name,
      'retry_count': retryCount,
      'next_retry_at': nextRetryAt?.millisecondsSinceEpoch,
      'last_error': lastError,
    };
  }

  factory Visit.fromMap(Map<String, dynamic> map) {
    return Visit(
      id: map['id'] as String,

      shopName: map['shop_name'] as String,

      outcome: VisitOutcome.values.byName(map['outcome'] as String),

      note: map['note'] as String,

      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),

      syncStatus: SyncStatus.values.byName(map['sync_status'] as String),

      retryCount: map['retry_count'] as int,

      nextRetryAt: map['next_retry_at'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(map['next_retry_at'] as int),

      lastError: map['last_error'] as String?,
    );
  }

  Map<String, dynamic> toApiJson() {
    return {
      'id': id,
      'shopName': shopName,
      'outcome': outcome.name,
      'note': note,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }
}
