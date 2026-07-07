class HistoryItem {
  final String id;
  final String ticketId;
  final String action;
  final Map<String, dynamic>? details;
  final String? userName;
  final DateTime createdAt;

  const HistoryItem({
    required this.id,
    required this.ticketId,
    required this.action,
    this.details,
    this.userName,
    required this.createdAt,
  });

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>?;
    return HistoryItem(
      id: (json['id'] as String?) ?? '',
      ticketId: (json['ticketId'] as String?) ?? '',
      action: (json['action'] as String?) ?? '',
      details: json['details'] as Map<String, dynamic>?,
      userName: user?['name'] as String?,
      createdAt: _parseDate(json['createdAt']),
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }

  String get description {
    if (details case {'ticketNumber': final tn}) {
      return '$action - $tn';
    }
    return action;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticketId': ticketId,
      'action': action,
      'details': details,
      'userName': userName,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
