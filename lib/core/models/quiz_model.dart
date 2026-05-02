/// Quiz model and related classes for AI-generated quizzes

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctAnswer; // index of correct option
  final String explanation;
  int? selectedAnswer;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
    this.selectedAnswer,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      question: json['question'] as String,
      options: List<String>.from(json['options'] as List),
      correctAnswer: json['correctAnswer'] as int,
      explanation: json['explanation'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
      'explanation': explanation,
    };
  }

  bool get isAnswered => selectedAnswer != null;
  bool get isCorrect => selectedAnswer == correctAnswer;
  String get correctOptionText => options[correctAnswer];
}

class QuizModel {
  final String id;
  final String documentId;
  final List<QuizQuestion> questions;
  final int totalQuestions;
  final int? score;
  final DateTime? completedAt;
  final DateTime createdAt;

  const QuizModel({
    required this.id,
    required this.documentId,
    required this.questions,
    required this.totalQuestions,
    this.score,
    this.completedAt,
    required this.createdAt,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    final questionsJson = json['questions'] as List;
    return QuizModel(
      id: json['id'] as String,
      documentId: json['document_id'] as String,
      questions: questionsJson
          .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
          .toList(),
      totalQuestions: json['total_questions'] as int,
      score: json['score'] as int?,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'document_id': documentId,
      'questions': questions.map((q) => q.toJson()).toList(),
      'total_questions': totalQuestions,
      'score': score,
      'completed_at': completedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get isCompleted => completedAt != null;
  int get answeredCount => questions.where((q) => q.isAnswered).length;
  int get correctCount => questions.where((q) => q.isCorrect).length;
  double get scorePercentage =>
      totalQuestions > 0 ? (correctCount / totalQuestions) * 100 : 0;

  String get scoreGrade {
    final pct = scorePercentage;
    if (pct >= 90) return 'A+';
    if (pct >= 80) return 'A';
    if (pct >= 70) return 'B';
    if (pct >= 60) return 'C';
    if (pct >= 50) return 'D';
    return 'F';
  }

  String get scoreEmoji {
    final pct = scorePercentage;
    if (pct >= 90) return '🏆';
    if (pct >= 80) return '🌟';
    if (pct >= 70) return '👍';
    if (pct >= 60) return '💪';
    if (pct >= 50) return '📖';
    return '🔄';
  }
}
