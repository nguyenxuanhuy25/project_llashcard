import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;

/// Service for Firebase Storage operations
class StorageService extends GetxService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload image to Firebase Storage and return download URL
  ///
  /// [file] - Image file to upload
  /// [storagePath] - Path in Firebase Storage (e.g., 'announcements/classId/announcementId')
  Future<String?> uploadImage(File file, String storagePath) async {
    try {
      final fileName = path.basename(file.path);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fullPath = '$storagePath/images/${timestamp}_$fileName';

      final ref = _storage.ref().child(fullPath);
      final uploadTask = await ref.putFile(file);
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể upload hình ảnh: $e',
          snackPosition: SnackPosition.TOP);
      return null;
    }
  }

  /// Upload file to Firebase Storage and return download URL
  ///
  /// [file] - File to upload
  /// [storagePath] - Path in Firebase Storage (e.g., 'announcements/classId/announcementId')
  Future<String?> uploadFile(File file, String storagePath) async {
    try {
      final fileName = path.basename(file.path);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fullPath = '$storagePath/files/${timestamp}_$fileName';

      final ref = _storage.ref().child(fullPath);
      final uploadTask = await ref.putFile(file);
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể upload file: $e',
          snackPosition: SnackPosition.TOP);
      return null;
    }
  }

  /// Delete file from Firebase Storage using download URL
  ///
  /// [downloadUrl] - The download URL of the file to delete
  Future<bool> deleteFile(String downloadUrl) async {
    try {
      final ref = _storage.refFromURL(downloadUrl);
      await ref.delete();
      return true;
    } catch (e) {
      // Silently fail - file might already be deleted
      return false;
    }
  }

  /// Delete multiple files from Firebase Storage
  ///
  /// [downloadUrls] - List of download URLs to delete
  Future<void> deleteFiles(List<String> downloadUrls) async {
    for (final url in downloadUrls) {
      await deleteFile(url);
    }
  }

  /// Get file size in bytes
  int getFileSize(File file) {
    return file.lengthSync();
  }

  /// Format file size to human readable string
  String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}
