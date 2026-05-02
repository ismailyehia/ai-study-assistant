/// Summary model for AI-generated document summaries
class SummaryModel {
  final String id;
  final String documentId;
  final String summaryType; // 'short', 'medium', 'detailed'
  final String content;
  final DateTime createdAt;

  const SummaryModel({
    required this.id,
    required this.documentId,
    required this.summaryType,
    required this.content,
    required this.createdAt,
  });

  factory SummaryModel.fromJson(Map<String, dynamic> json) {
    return SummaryModel(
      id: json['id'] as String,
      documentId: json['document_id'] as String,
      summaryType: json['summary_type'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'document_id': documentId,
      'summary_type': summaryType,
      'content': content,
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get typeLabel {
    switch (summaryType) {
      case 'short':
        return 'Short Summary';
      case 'medium':
        return 'Medium Summary';
      case 'detailed':
        return 'Detailed Summary';
      default:
        return 'Summary';
    }
  }

  String get typeEmoji {
    switch (summaryType) {
      case 'short':
        return '⚡';
      case 'medium':
        return '📝';
      case 'detailed':
        return '📚';
      default:
        return '📄';
    }
  }
}
