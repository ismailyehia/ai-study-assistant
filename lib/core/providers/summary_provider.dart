import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/summary_model.dart';
import '../services/ai_service.dart';
import '../services/supabase_service.dart';

/// Provider for AI-generated summaries
class SummaryProvider extends ChangeNotifier {
  SummaryModel? _currentSummary;
  List<SummaryModel> _summaries = [];
  String _selectedType = 'medium';
  bool _isGenerating = false;
  String? _error;

  // ── Getters ──
  SummaryModel? get currentSummary => _currentSummary;
  List<SummaryModel> get summaries => _summaries;
  String get selectedType => _selectedType;
  bool get isGenerating => _isGenerating;
  String? get error => _error;

  // ── Set Summary Type ──
  void setType(String type) {
    _selectedType = type;
    // Check if we already have this type cached
    final existing = _summaries.where((s) => s.summaryType == type);
    if (existing.isNotEmpty) {
      _currentSummary = existing.first;
    } else {
      _currentSummary = null;
    }
    notifyListeners();
  }

  // ── Generate Summary ──
  Future<void> generateSummary({
    required String documentId,
    required String documentText,
    String? type,
  }) async {
    final summaryType = type ?? _selectedType;

    _isGenerating = true;
    _error = null;
    notifyListeners();

    try {
      // Call AI service
      final content = await AIService.generateSummary(
        text: documentText,
        type: summaryType,
      );

      // Create summary model
      final summary = SummaryModel(
        id: const Uuid().v4(),
        documentId: documentId,
        summaryType: summaryType,
        content: content,
        createdAt: DateTime.now(),
      );

      // Save to database
      await SupabaseService.from('summaries').insert(summary.toJson());

      // Update local state
      _summaries.removeWhere(
          (s) => s.documentId == documentId && s.summaryType == summaryType);
      _summaries.add(summary);
      _currentSummary = summary;
    } catch (e) {
      _error = 'Failed to generate summary: $e';
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  // ── Load Existing Summaries for a Document ──
  Future<void> loadSummaries(String documentId) async {
    _isGenerating = true;
    _error = null;
    notifyListeners();

    try {
      final data = await SupabaseService.from('summaries')
          .select()
          .eq('document_id', documentId)
          .order('created_at', ascending: false);

      _summaries = (data as List)
          .map((json) => SummaryModel.fromJson(json as Map<String, dynamic>))
          .toList();

      // Set current summary to selected type if available
      final matching =
          _summaries.where((s) => s.summaryType == _selectedType);
      if (matching.isNotEmpty) {
        _currentSummary = matching.first;
      } else if (_summaries.isNotEmpty) {
        _currentSummary = _summaries.first;
        _selectedType = _currentSummary!.summaryType;
      } else {
        _currentSummary = null;
      }
    } catch (e) {
      _error = 'Failed to load summaries: $e';
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void reset() {
    _currentSummary = null;
    _summaries = [];
    _selectedType = 'medium';
    _isGenerating = false;
    _error = null;
    notifyListeners();
  }
}
