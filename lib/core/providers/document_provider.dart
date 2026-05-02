import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import '../../config/constants.dart';
import '../models/document_model.dart';
import '../services/supabase_service.dart';
import '../services/storage_service.dart';
import '../services/pdf_service.dart';

/// Provider for managing document operations (upload, list, delete)
class DocumentProvider extends ChangeNotifier {
  List<DocumentModel> _documents = [];
  DocumentModel? _selectedDocument;
  bool _isLoading = false;
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String? _error;

  // ── Getters ──
  List<DocumentModel> get documents => _documents;
  DocumentModel? get selectedDocument => _selectedDocument;
  bool get isLoading => _isLoading;
  bool get isUploading => _isUploading;
  double get uploadProgress => _uploadProgress;
  String? get error => _error;
  int get documentCount => _documents.length;

  // ── Load Documents ──
  Future<void> loadDocuments() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await SupabaseService.from('documents')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      _documents = (data as List)
          .map((json) => DocumentModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _error = 'Failed to load documents: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Upload Document ──
  Future<DocumentModel?> uploadDocument() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) {
      _error = 'Please log in to upload documents';
      notifyListeners();
      return null;
    }

    try {
      // Pick file
      final file = await StorageService.pickDocument();
      if (file == null) return null;

      _isUploading = true;
      _uploadProgress = 0.0;
      _error = null;
      notifyListeners();

      // Simulate progress while uploading
      _uploadProgress = 0.2;
      notifyListeners();

      // Upload to Supabase Storage
      final fileUrl = await StorageService.uploadFile(
        filePath: file.path!,
        fileName: file.name,
        userId: userId,
      );

      _uploadProgress = 0.5;
      notifyListeners();

      // Extract text from file
      String? extractedText;
      int pageCount = 1;
      final fileType = StorageService.getFileType(file.name);

      if (fileType == 'pdf') {
        try {
          extractedText = await PdfService.extractTextFromPdf(file.path!);
          pageCount = await PdfService.getPageCount(file.path!);
        } catch (e) {
          // PDF text extraction failed — continue with null
          extractedText = null;
        }
      } else if (fileType == 'image') {
        // For images, use OpenAI Vision to extract text
        try {
          extractedText = await _extractTextFromImage(file.path!);
        } catch (e) {
          extractedText = null;
        }
      }

      _uploadProgress = 0.8;
      notifyListeners();

      // Save document record to database
      final docId = const Uuid().v4();
      final document = DocumentModel(
        id: docId,
        userId: userId,
        title: file.name.replaceAll(RegExp(r'\.[^.]+$'), ''),
        fileUrl: fileUrl,
        fileType: fileType,
        extractedText: extractedText,
        pageCount: pageCount,
        createdAt: DateTime.now(),
      );

      await SupabaseService.from('documents').insert(document.toJson());

      _documents.insert(0, document);
      _uploadProgress = 1.0;
      notifyListeners();

      // Reset upload state after delay
      await Future.delayed(const Duration(milliseconds: 500));
      _isUploading = false;
      _uploadProgress = 0.0;
      notifyListeners();

      return document;
    } catch (e) {
      _error = 'Upload failed: $e';
      _isUploading = false;
      _uploadProgress = 0.0;
      notifyListeners();
      return null;
    }
  }

  // ── Select Document ──
  void selectDocument(DocumentModel document) {
    _selectedDocument = document;
    notifyListeners();
  }

  // ── Delete Document ──
  Future<bool> deleteDocument(String documentId) async {
    _error = null;

    try {
      final doc = _documents.firstWhere((d) => d.id == documentId);

      // Delete from storage
      await StorageService.deleteFile(doc.fileUrl);

      // Delete from database (cascades to summaries, quizzes, chats)
      await SupabaseService.from('documents')
          .delete()
          .eq('id', documentId);

      _documents.removeWhere((d) => d.id == documentId);
      if (_selectedDocument?.id == documentId) {
        _selectedDocument = null;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete document: $e';
      notifyListeners();
      return false;
    }
  }

  // ── Get Recent Documents ──
  List<DocumentModel> get recentDocuments {
    return _documents.take(5).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Extract text from an image using OpenAI Vision API
  Future<String?> _extractTextFromImage(String imagePath) async {
    try {
      final bytes = await File(imagePath).readAsBytes();
      final base64Image = base64Encode(bytes);

      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${AppConstants.openAiApiKey}',
        },
        body: jsonEncode({
          'model': 'gpt-4o-mini',
          'messages': [
            {
              'role': 'user',
              'content': [
                {
                  'type': 'text',
                  'text': 'Extract all the text from this image. If it contains study material, notes, or educational content, transcribe it completely. If it\'s a diagram or figure, describe it in detail.',
                },
                {
                  'type': 'image_url',
                  'image_url': {
                    'url': 'data:image/jpeg;base64,$base64Image',
                  },
                },
              ],
            },
          ],
          'max_tokens': 2000,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] as String;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
