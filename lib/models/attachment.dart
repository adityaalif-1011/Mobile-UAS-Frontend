import '../config/constants.dart';

class Attachment {
  final String id;
  final String filename;
  final String originalName;
  final String mimetype;
  final int size;
  final String url;
  final String ticketId;
  final String? commentId;
  final String uploadedById;
  final DateTime createdAt;

  const Attachment({
    required this.id,
    required this.filename,
    required this.originalName,
    required this.mimetype,
    required this.size,
    required this.url,
    required this.ticketId,
    this.commentId,
    required this.uploadedById,
    required this.createdAt,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    final filename = (json['filename'] as String?) ?? '';
    return Attachment(
      id: (json['id'] as String?) ?? '',
      filename: filename,
      originalName: (json['originalName'] as String?) ?? filename,
      mimetype: (json['mimetype'] as String?) ?? '',
      size: json['size'] as int? ?? 0,
      url: filename.isNotEmpty
          ? '${AppConstants.apiBaseUrl}/uploads/$filename'
          : '',
      ticketId: (json['ticketId'] as String?) ?? '',
      commentId: json['commentId'] as String?,
      uploadedById: (json['uploadedById'] as String?) ?? '',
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
      'filename': filename,
      'originalName': originalName,
      'mimetype': mimetype,
      'size': size,
      'url': url,
      'ticketId': ticketId,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
