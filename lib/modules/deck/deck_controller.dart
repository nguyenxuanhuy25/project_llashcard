import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';
import 'dart:convert';
import 'dart:io';
import '../../app/services/firestore_service.dart';
import '../../app/routes/app_routes.dart';

/// Controller for Deck detail page - manages flashcards from Firestore
class DeckController extends GetxController {
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  final ImagePicker _imagePicker = ImagePicker();

  late final String deckId;
  late final String deckName;

  // Form controllers
  final frontController = TextEditingController();
  final backController = TextEditingController();

  // MCQ options (if enabled)
  final isMultipleChoice = false.obs;
  final option2Controller = TextEditingController();
  final option3Controller = TextEditingController();
  final option4Controller = TextEditingController();

  // Image state
  final Rxn<String> selectedImageBase64 = Rxn<String>();

  // Selection state for studying specific cards
  final RxSet<String> selectedCardIds = <String>{}.obs;

  /// Check if a card is selected
  bool isCardSelected(String cardId) => selectedCardIds.contains(cardId);

  /// Toggle card selection (star)
  void toggleCardSelection(String cardId) {
    if (selectedCardIds.contains(cardId)) {
      selectedCardIds.remove(cardId);
    } else {
      selectedCardIds.add(cardId);
    }
  }

  /// Select all cards
  void selectAllCards(List<String> cardIds) {
    selectedCardIds.addAll(cardIds);
  }

  /// Clear all selections
  void clearSelection() {
    selectedCardIds.clear();
  }

  /// Get number of selected cards
  int get selectedCount => selectedCardIds.length;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    deckId = args?['deckId'] ?? '';
    deckName = args?['deckName'] ?? 'decks'.tr;
  }

  @override
  void onClose() {
    frontController.dispose();
    backController.dispose();
    option2Controller.dispose();
    option3Controller.dispose();
    option4Controller.dispose();
    super.onClose();
  }

  /// Stream of flashcards
  Stream<QuerySnapshot> get flashcardsStream =>
      _firestoreService.getFlashcards(deckId);

  /// Pick image from gallery
  Future<void> pickImage() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 70,
    );
    if (image != null) {
      final bytes = await File(image.path).readAsBytes();
      selectedImageBase64.value = base64Encode(bytes);
    }
  }

  /// Remove selected image
  void removeImage() {
    selectedImageBase64.value = null;
  }

  /// Create a new flashcard
  Future<void> createFlashcard() async {
    frontController.clear();
    backController.clear();
    selectedImageBase64.value = null;
    isMultipleChoice.value = false;
    option2Controller.clear();
    option3Controller.clear();
    option4Controller.clear();

    final result = await Get.dialog<bool>(
      _buildFlashcardDialog(isEdit: false),
    );

    if (result == true &&
        frontController.text.isNotEmpty &&
        backController.text.isNotEmpty) {
      List<String>? options;
      if (isMultipleChoice.value) {
        options = [
          backController.text.trim(),
          option2Controller.text.trim(),
          option3Controller.text.trim(),
          option4Controller.text.trim(),
        ];
      }

      await _firestoreService.addFlashcard(
        deckId: deckId,
        frontText: frontController.text.trim(),
        backText: backController.text.trim(),
        imageBase64: selectedImageBase64.value,
        options: options,
      );
      Get.snackbar(
        'success'.tr,
        'card_added'.tr,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.withAlpha(204),
        colorText: Colors.white,
      );
    }
  }

  /// Edit a flashcard
  Future<void> editFlashcard(String cardId, String front, String back,
      {String? imageBase64, List<dynamic>? options}) async {
    frontController.text = front;
    backController.text = back;
    selectedImageBase64.value = imageBase64;

    if (options != null && options.length >= 2) {
      isMultipleChoice.value = true;
      option2Controller.text = options.length > 1 ? options[1] : '';
      option3Controller.text = options.length > 2 ? options[2] : '';
      option4Controller.text = options.length > 3 ? options[3] : '';
    } else {
      isMultipleChoice.value = false;
      option2Controller.clear();
      option3Controller.clear();
      option4Controller.clear();
    }

    final result = await Get.dialog<bool>(
      _buildFlashcardDialog(isEdit: true),
    );

    if (result == true &&
        frontController.text.isNotEmpty &&
        backController.text.isNotEmpty) {
      List<String>? finalOptions;
      if (isMultipleChoice.value) {
        finalOptions = [
          backController.text.trim(),
          option2Controller.text.trim(),
          option3Controller.text.trim(),
          option4Controller.text.trim(),
        ];
      }

      await _firestoreService.updateFlashcard(
        deckId: deckId,
        cardId: cardId,
        frontText: frontController.text.trim(),
        backText: backController.text.trim(),
        imageBase64: selectedImageBase64.value,
        options: finalOptions,
      );
      Get.snackbar(
        'success'.tr,
        'card_updated'.tr,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.blue.withAlpha(204),
        colorText: Colors.white,
      );
    }
  }

  /// Delete a flashcard
  Future<void> deleteFlashcard(String cardId) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: Text('delete_card'.tr),
        content: Text('confirm_delete_card'.tr),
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
      await _firestoreService.deleteFlashcard(deckId, cardId);
      Get.snackbar(
        'deleted'.tr,
        'card_deleted'.tr,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.withAlpha(204),
        colorText: Colors.white,
      );
    }
  }

  /// Start study mode with flashcards
  void startStudy(List<Map<String, dynamic>> cards) {
    if (cards.isEmpty) {
      Get.snackbar('info'.tr, 'no_cards_to_study'.tr,
          snackPosition: SnackPosition.TOP);
      return;
    }
    Get.toNamed(Routes.STUDY, arguments: {
      'deckId': deckId,
      'cards': cards,
    });
  }

  /// Start study mode with only selected cards
  void startStudySelected(List<Map<String, dynamic>> allCards) {
    final selectedCards =
        allCards.where((card) => selectedCardIds.contains(card['id'])).toList();

    if (selectedCards.isEmpty) {
      Get.snackbar('info'.tr, 'no_selected_cards_to_study'.tr,
          snackPosition: SnackPosition.TOP);
      return;
    }
    Get.toNamed(Routes.STUDY, arguments: {
      'deckId': deckId,
      'cards': selectedCards,
    });
  }

  /// Import cards from CSV to current deck
  Future<void> importCardsFromCSV() async {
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

      Get.snackbar(
        'success'.tr,
        'import_success'.trParams({'count': count.toString()}),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.withAlpha(204),
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        'import_error'.trParams({'error': e.toString()}),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.withAlpha(204),
        colorText: Colors.white,
      );
    }
  }

  /// Build flashcard dialog
  Widget _buildFlashcardDialog({required bool isEdit}) {
    return AlertDialog(
      title: Text(isEdit ? 'edit_card'.tr : 'add_new_card'.tr),
      content: SizedBox(
        width: 350, // Finite width helps avoid layout errors in Dialogs
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: frontController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'front_side_label'.tr,
                  hintText: 'front_side_hint'.tr,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: backController,
                decoration: InputDecoration(
                  labelText: 'back_side_label'.tr,
                  hintText: 'back_side_hint'.tr,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Image picker section
              Obx(() {
                final imageData = selectedImageBase64.value;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (imageData != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          base64Decode(imageData),
                          height: 150,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: removeImage,
                        icon: const Icon(Icons.delete, color: Colors.red),
                        label: Text('remove_image'.tr,
                            style: const TextStyle(color: Colors.red)),
                      ),
                    ] else
                      OutlinedButton.icon(
                        onPressed: pickImage,
                        icon: const Icon(Icons.image),
                        label: Text('add_image'.tr),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                  ],
                );
              }),
              const SizedBox(height: 16),
              // MCQ Toggle
              Obx(() => SwitchListTile(
                    title: Text('multiple_choice_mode'.tr),
                    subtitle: Text('mc_subtitle'.tr),
                    value: isMultipleChoice.value,
                    onChanged: (v) => isMultipleChoice.value = v,
                    contentPadding: EdgeInsets.zero,
                  )),
              Obx(() => isMultipleChoice.value
                  ? Column(
                      children: [
                        const SizedBox(height: 8),
                        _buildOptionField(
                            option2Controller, 'option_b_hint'.tr),
                        const SizedBox(height: 12),
                        _buildOptionField(
                            option3Controller, 'option_c_hint'.tr),
                        const SizedBox(height: 12),
                        _buildOptionField(
                            option4Controller, 'option_d_hint'.tr),
                      ],
                    )
                  : const SizedBox.shrink()),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: Text('cancel'.tr),
        ),
        ElevatedButton(
          onPressed: () => Get.back(result: true),
          child: Text(isEdit ? 'save'.tr : 'add'.tr),
        ),
      ],
    );
  }

  Widget _buildOptionField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        isDense: true,
      ),
    );
  }
}
