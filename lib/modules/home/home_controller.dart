import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../app/services/firestore_service.dart';
import '../../app/routes/app_routes.dart';

/// Controller for Home page - manages decks from Firestore
class HomeController extends GetxController {
  final FirestoreService _firestoreService = Get.find<FirestoreService>();

  final RxBool isLoading = true.obs;
  final RxString searchQuery = ''.obs;

  // Form controllers
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();

  // Scaffold key for drawer control
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  /// Open drawer
  void openDrawer() {
    scaffoldKey.currentState?.openDrawer();
  }

  /// Close drawer
  void closeDrawer() {
    scaffoldKey.currentState?.closeDrawer();
  }

  @override
  void onClose() {
    nameController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  /// Stream of all decks from Firestore
  Stream<QuerySnapshot> get decksStream => _firestoreService.getAllDecks();

  /// Create a new deck
  Future<void> createDeck() async {
    nameController.clear();
    descriptionController.clear();

    final result = await Get.dialog<bool>(
      _buildDeckDialog(isEdit: false),
    );

    if (result == true && nameController.text.isNotEmpty) {
      final deckId = await _firestoreService.createDeck(
        name: nameController.text.trim(),
        description: descriptionController.text.trim(),
      );
      if (deckId != null) {
        Get.snackbar(
          'Thành công',
          'Đã tạo bài học',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green.withAlpha(204),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      }
    }
  }

  /// Delete deck
  Future<void> deleteDeck(String deckId, String deckName) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Xóa bài học'),
        content: Text(
            'Bạn có chắc muốn xóa "$deckName"?\n\nTất cả thẻ trong bài học sẽ bị xóa.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _firestoreService.deleteDeck(deckId);
      Get.snackbar(
        'Đã xóa',
        'Bài học "$deckName" đã xóa',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.withAlpha(204),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    }
  }

  /// Navigate to deck detail
  void openDeck(String deckId, String deckName) {
    Get.toNamed(
      Routes.DECK_DETAIL,
      arguments: {'deckId': deckId, 'deckName': deckName},
    );
  }

  /// Build deck creation/edit dialog
  Widget _buildDeckDialog({required bool isEdit}) {
    return AlertDialog(
      title: Text(isEdit ? 'Sửa bài học' : 'Tạo bài học mới'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameController,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Tên bài học',
              hintText: 'VD: Từ vựng Unit 1',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: descriptionController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Mô tả (tùy chọn)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: () => Get.back(result: true),
          child: Text(isEdit ? 'Lưu' : 'Tạo'),
        ),
      ],
    );
  }
}
