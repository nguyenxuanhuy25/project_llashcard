import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../app/services/firestore_service.dart';
import '../../app/routes/app_routes.dart';
import 'deck_dialog.dart';

/// Controller for Home page - manages decks from Firestore
class HomeController extends GetxController {
  final FirestoreService _firestoreService = Get.find<FirestoreService>();

  final RxBool isLoading = true.obs;
  final RxString searchQuery = ''.obs;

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
    super.onClose();
  }

  /// Stream of all decks from Firestore
  Stream<QuerySnapshot> get decksStream => _firestoreService.getAllDecks();

  /// Create a new deck
  Future<void> createDeck() async {
    final result = await showDialog<Map<String, String>>(
      context: Get.context!,
      barrierDismissible: false,
      builder: (context) => const DeckDialog(isEdit: false),
    );

    if (result != null) {
      final deckId = await _firestoreService.createDeck(
        name: result['name'] ?? '',
        description: result['description'] ?? '',
      );
      if (deckId != null) {
        Get.snackbar(
          'success'.tr,
          'deck_created'.tr,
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
        title: Text('delete_deck_dialog_title'.tr),
        content: Text('delete_deck_confirm_msg'.trParams({'name': deckName})),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('cancel'.tr),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('delete'.tr),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _firestoreService.deleteDeck(deckId);
      Get.snackbar(
        'deleted'.tr,
        'deck_deleted_msg'.trParams({'name': deckName}),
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
}
