import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/chat_message_model.dart';
import '../services/ai_service.dart';
import '../services/supabase_service.dart';

/// Provider for document-based AI chat
class ChatProvider extends ChangeNotifier {
  List<ChatMessageModel> _messages = [];
  bool _isTyping = false;
  String? _error;
  String? _currentDocumentId;
  String? _currentDocumentText;

  List<ChatMessageModel> get messages => _messages;
  bool get isTyping => _isTyping;
  String? get error => _error;
  bool get hasMessages => _messages.isNotEmpty;

  Future<void> initializeChat({
    required String documentId,
    required String documentText,
  }) async {
    _currentDocumentId = documentId;
    _currentDocumentText = documentText;
    _messages = [];
    _error = null;
    notifyListeners();
    await _loadChatHistory(documentId);
  }

  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty) return;
    if (_currentDocumentId == null || _currentDocumentText == null) return;

    final userId = SupabaseService.currentUserId ?? 'local';

    final userMessage = ChatMessageModel(
      id: const Uuid().v4(),
      documentId: _currentDocumentId!,
      userId: userId,
      role: 'user',
      content: content.trim(),
      createdAt: DateTime.now(),
    );

    _messages.add(userMessage);
    _isTyping = true;
    _error = null;
    notifyListeners();

    try {
      final conversationHistory = _messages
          .where((m) => m != userMessage)
          .map((m) => {'role': m.role, 'content': m.content})
          .toList();

      final response = await AIService.chatWithDocument(
        documentText: _currentDocumentText!,
        conversationHistory: conversationHistory,
        userMessage: content.trim(),
      );

      final assistantMessage = ChatMessageModel(
        id: const Uuid().v4(),
        documentId: _currentDocumentId!,
        userId: userId,
        role: 'assistant',
        content: response,
        createdAt: DateTime.now(),
      );

      _messages.add(assistantMessage);
      _saveMessage(userMessage);
      _saveMessage(assistantMessage);
    } catch (e) {
      _error = 'Failed to get response. Please try again.';
    } finally {
      _isTyping = false;
      notifyListeners();
    }
  }

  Future<void> _loadChatHistory(String documentId) async {
    try {
      final data = await SupabaseService.from('chat_messages')
          .select()
          .eq('document_id', documentId)
          .order('created_at', ascending: true);
      _messages = (data as List)
          .map((json) => ChatMessageModel.fromJson(json as Map<String, dynamic>))
          .toList();
      notifyListeners();
    } catch (e) {
      // Start fresh
    }
  }

  Future<void> _saveMessage(ChatMessageModel message) async {
    try {
      await SupabaseService.from('chat_messages').insert(message.toJson());
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> clearChat() async {
    if (_currentDocumentId == null) return;
    try {
      await SupabaseService.from('chat_messages')
          .delete()
          .eq('document_id', _currentDocumentId!);
    } catch (e) {}
    _messages = [];
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void reset() {
    _messages = [];
    _isTyping = false;
    _error = null;
    _currentDocumentId = null;
    _currentDocumentText = null;
    notifyListeners();
  }
}
