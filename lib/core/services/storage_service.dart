import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:uuid/uuid.dart';
import 'supabase_service.dart';
import '../../config/constants.dart';

/// Service for file upload and storage operations
class StorageService {
  static const _uuid = Uuid();

  /// Pick a document (PDF or image) from the device
  static Future<PlatformFile?> pickDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
      allowMultiple: false,
    );

    if (result != null && result.files.isNotEmpty) {
      return result.files.first;
    }
    return null;
  }

  /// Pick an image from the device
  static Future<PlatformFile?> pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );

    if (result != null && result.files.isNotEmpty) {
      return result.files.first;
    }
    return null;
  }

  /// Upload a file to Supabase storage
  static Future<String> uploadFile({
    required String filePath,
    required String fileName,
    required String userId,
  }) async {
    final file = File(filePath);
    final extension = fileName.split('.').last.toLowerCase();
    final uniqueName = '${_uuid.v4()}.$extension';
    final storagePath = '$userId/$uniqueName';

    await SupabaseService.storage
        .from(AppConstants.documentsBucket)
        .upload(storagePath, file);

    // Get the public URL
    final url = SupabaseService.storage
        .from(AppConstants.documentsBucket)
        .getPublicUrl(storagePath);

    return url;
  }

  /// Delete a file from Supabase storage
  static Future<void> deleteFile(String fileUrl) async {
    // Extract the path from the URL
    final uri = Uri.parse(fileUrl);
    final pathSegments = uri.pathSegments;
    final storagePath =
        pathSegments.sublist(pathSegments.indexOf('documents') + 1).join('/');

    await SupabaseService.storage
        .from(AppConstants.documentsBucket)
        .remove([storagePath]);
  }

  /// Get file type from extension
  static String getFileType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    if (extension == 'pdf') return 'pdf';
    if (['png', 'jpg', 'jpeg', 'gif', 'webp'].contains(extension)) {
      return 'image';
    }
    return 'unknown';
  }

  /// Format file size to human-readable string
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
