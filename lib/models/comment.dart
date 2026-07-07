import 'user.dart';

class Comment {
  final String id;
  final String content;
  final String ticketId;
  final User? user;
  final DateTime createdAt;

  const Comment({
    required this.id,
    required this.content,
    required this.ticketId,
    this.user,
    required this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: (json['id'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
      ticketId: (json['ticketId'] as String?) ?? '',
      user: json['user'] != null
          ? User.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      createdAt: _parseDate(json['createdAt']),
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'ticketId': ticketId,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
