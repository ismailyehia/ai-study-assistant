/// Document model representing an uploaded study material
class DocumentModel {
  final String id;
  final String userId;
  final String title;
  final String fileUrl;
  final String fileType; // 'pdf' or 'image'
  final String? extractedText;
  final int pageCount;
  final DateTime createdAt;

  const DocumentModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.fileUrl,
    required this.fileType,
    this.extractedText,
    this.pageCount = 1,
    required this.createdAt,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      fileUrl: json['file_url'] as String,
      fileType: json['file_type'] as String,
      extractedText: json['extracted_text'] as String?,
      pageCount: json['page_count'] as int? ?? 1,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'file_url': fileUrl,
      'file_type': fileType,
      'extracted_text': extractedText,
      'page_count': pageCount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  DocumentModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? fileUrl,
    String? fileType,
    String? extractedText,
    int? pageCount,
    DateTime? createdAt,
  }) {
    return DocumentModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      fileUrl: fileUrl ?? this.fileUrl,
      fileType: fileType ?? this.fileType,
      extractedText: extractedText ?? this.extractedText,
      pageCount: pageCount ?? this.pageCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isPdf => fileType == 'pdf';
  bool get isImage => fileType == 'image';
  bool get hasExtractedText =>
      extractedText != null && extractedText!.isNotEmpty;

  String get fileIcon => isPdf ? '📄' : '🖼️';
  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }
}
