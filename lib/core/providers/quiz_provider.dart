import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/quiz_model.dart';
import '../services/ai_service.dart';
import '../services/supabase_service.dart';

/// Provider for AI-generated quizzes
class QuizProvider extends ChangeNotifier {
  QuizModel? _currentQuiz;
  List<QuizModel> _quizHistory = [];
  int _currentQuestionIndex = 0;
  bool _isGenerating = false;
  bool _showResult = false;
  bool _showExplanation = false;
  String? _error;

  // ── Getters ──
  QuizModel? get currentQuiz => _currentQuiz;
  List<QuizModel> get quizHistory => _quizHistory;
  int get currentQuestionIndex => _currentQuestionIndex;
  bool get isGenerating => _isGenerating;
  bool get showResult => _showResult;
  bool get showExplanation => _showExplanation;
  String? get error => _error;

  QuizQuestion? get currentQuestion {
    if (_currentQuiz == null) return null;
    if (_currentQuestionIndex >= _currentQuiz!.questions.length) return null;
    return _currentQuiz!.questions[_currentQuestionIndex];
  }

  bool get isLastQuestion {
    if (_currentQuiz == null) return false;
    return _currentQuestionIndex >= _currentQuiz!.questions.length - 1;
  }

  double get progress {
    if (_currentQuiz == null) return 0;
    return (_currentQuestionIndex + 1) / _currentQuiz!.questions.length;
  }

  int get totalQuizzesTaken => _quizHistory.length;
  double get averageScore {
    if (_quizHistory.isEmpty) return 0;
    final totalScore = _quizHistory.fold<double>(
      0,
      (sum, quiz) => sum + quiz.scorePercentage,
    );
    return totalScore / _quizHistory.length;
  }

  // ── Generate Quiz ──
  Future<void> generateQuiz({
    required String documentId,
    required String documentText,
    int questionCount = 10,
    String quizType = 'mcq',
  }) async {
    _isGenerating = true;
    _error = null;
    _showResult = false;
    _currentQuestionIndex = 0;
    notifyListeners();

    try {
      final response = await AIService.generateQuiz(
        text: documentText,
        questionCount: questionCount,
        quizType: quizType,
      );

      // Parse JSON response
      final cleanResponse = _extractJson(response);
      final List<dynamic> questionsJson = jsonDecode(cleanResponse);

      final questions = questionsJson
          .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
          .toList();

      _currentQuiz = QuizModel(
        id: const Uuid().v4(),
        documentId: documentId,
        questions: questions,
        totalQuestions: questions.length,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      _error = 'Failed to generate quiz: $e';
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  // ── Answer Question ──
  void answerQuestion(int optionIndex) {
    if (currentQuestion == null || currentQuestion!.isAnswered) return;

    currentQuestion!.selectedAnswer = optionIndex;
    _showExplanation = true;
    notifyListeners();
  }

  // ── Next Question ──
  void nextQuestion() {
    if (_currentQuiz == null) return;

    _showExplanation = false;

    if (isLastQuestion) {
      _completeQuiz();
    } else {
      _currentQuestionIndex++;
      notifyListeners();
    }
  }

  // ── Complete Quiz ──
  Future<void> _completeQuiz() async {
    if (_currentQuiz == null) return;

    _showResult = true;
    notifyListeners();

    // Save quiz result
    try {
      final quizData = _currentQuiz!.toJson();
      quizData['score'] = _currentQuiz!.correctCount;
      quizData['completed_at'] = DateTime.now().toIso8601String();

      await SupabaseService.from('quizzes').insert(quizData);
      _quizHistory.insert(0, _currentQuiz!);
    } catch (e) {
      // Silently fail — quiz result is still shown locally
    }
  }

  // ── Load Quiz History ──
  Future<void> loadQuizHistory(String documentId) async {
    try {
      final data = await SupabaseService.from('quizzes')
          .select()
          .eq('document_id', documentId)
          .order('created_at', ascending: false);

      _quizHistory = (data as List)
          .map((json) => QuizModel.fromJson(json as Map<String, dynamic>))
          .toList();
      notifyListeners();
    } catch (e) {
      // Silently fail
    }
  }

  // ── Reset Quiz ──
  void resetQuiz() {
    _currentQuiz = null;
    _currentQuestionIndex = 0;
    _showResult = false;
    _showExplanation = false;
    _error = null;
    notifyListeners();
  }

  // ── Extract JSON from AI response ──
  String _extractJson(String response) {
    // Try to find JSON array in the response
    final startIndex = response.indexOf('[');
    final endIndex = response.lastIndexOf(']');

    if (startIndex != -1 && endIndex != -1 && endIndex > startIndex) {
      return response.substring(startIndex, endIndex + 1);
    }

    return response;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
