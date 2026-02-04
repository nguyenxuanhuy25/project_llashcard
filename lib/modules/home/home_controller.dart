import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';
import 'dart:convert';
import 'dart:io';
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

  /// Import a deck from CSV
  Future<void> importDeckFromCSV() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result == null || result.files.single.path == null) return;

      final file = File(result.files.single.path!);
      final input = file.openRead();
      final fields = await input
          .transform(utf8.decoder)
          .transform(const CsvToListConverter())
          .toList();

      if (fields.isEmpty) return;

      // Ask for deck name
      final deckName = await Get.dialog<String>(
        AlertDialog(
          title: Text('import_deck_name_prompt'.tr),
          content: TextField(
            autofocus: true,
            onSubmitted: (val) => Get.back(result: val),
            decoration: InputDecoration(
              hintText: 'example_deck_name'.tr,
              helperText: 'import_instruction'.tr,
              helperMaxLines: 2,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: Text('cancel'.tr),
            ),
          ],
        ),
      );

      if (deckName == null || deckName.trim().isEmpty) return;

      isLoading.value = true;

      // Create deck
      final deckId = await _firestoreService.createDeck(
        name: deckName.trim(),
        description: 'Imported from CSV',
      );

      if (deckId == null) throw Exception('Failed to create deck');

      int count = 0;
      for (final row in fields) {
        if (row.length >= 2) {
          final front = row[0].toString().trim();
          final back = row[1].toString().trim();

          if (front.isNotEmpty && back.isNotEmpty) {
            await _firestoreService.addFlashcard(
              deckId: deckId,
              frontText: front,
              backText: back,
            );
            count++;
          }
        }
      }

      isLoading.value = false;

      Get.snackbar(
        'success'.tr,
        'import_success'.trParams({'count': count.toString()}),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.withAlpha(204),
        colorText: Colors.white,
      );
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'error'.tr,
        'import_error'.trParams({'error': e.toString()}),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.withAlpha(204),
        colorText: Colors.white,
      );
    }
  }
}
