enum SyncStatus { pending, syncing, synced, failed }

class ReimbursementDraft {
  const ReimbursementDraft({
    required this.localId,
    required this.date,
    required this.placeName,
    required this.totalCost,
    required this.status,
    this.notes,
    this.createdAt,
  });

  factory ReimbursementDraft.fromJson(Map<String, dynamic> json) {
    return ReimbursementDraft(
      localId: json['localId'] as String,
      date: DateTime.parse(json['date'] as String),
      placeName: json['placeName'] as String,
      totalCost: json['totalCost'] as int,
      notes: json['notes'] as String?,
      status: SyncStatus.values.byName(json['status'] as String),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    );
  }

  final String localId;
  final DateTime date;
  final String placeName;
  final int totalCost;
  final String? notes;
  final SyncStatus status;
  final DateTime? createdAt;

  ReimbursementDraft copyWith({SyncStatus? status}) {
    return ReimbursementDraft(
      localId: localId,
      date: date,
      placeName: placeName,
      totalCost: totalCost,
      notes: notes,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'localId': localId,
    'date': _dateOnly(date),
    'placeName': placeName,
    'totalCost': totalCost,
    'notes': notes,
    'status': status.name,
    'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
  };

  Map<String, dynamic> toApiJson() => {
    'date': _dateOnly(date),
    'placeName': placeName,
    'totalCost': totalCost,
    'notes': notes,
  };
}

String _dateOnly(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
