import 'user.dart';
import 'comment.dart';
import 'attachment.dart';

class Ticket {
  final String id;
  final String ticketNumber;
  final String title;
  final String description;
  final String status;
  final String priority;
  final String category;
  final User? createdBy;
  final User? assignedTo;
  final List<Comment>? comments;
  final List<Attachment>? attachments;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Ticket({
    required this.id,
    required this.ticketNumber,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.category,
    this.createdBy,
    this.assignedTo,
    this.comments,
    this.attachments,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: (json['id'] as String?) ?? '',
      ticketNumber: (json['ticketNumber'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      status: (json['status'] as String?) ?? '',
      priority: (json['priority'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      createdBy: json['createdBy'] != null
          ? User.fromJson(json['createdBy'] as Map<String, dynamic>)
          : null,
      assignedTo: json['assignedTo'] != null
          ? User.fromJson(json['assignedTo'] as Map<String, dynamic>)
          : null,
      comments: (json['comments'] as List<dynamic>?)
          ?.map((e) => Comment.fromJson(e as Map<String, dynamic>))
          .toList(),
      attachments: (json['attachments'] as List<dynamic>?)
          ?.map((e) => Attachment.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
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
      'ticketNumber': ticketNumber,
      'title': title,
      'description': description,
      'status': status,
      'priority': priority,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
