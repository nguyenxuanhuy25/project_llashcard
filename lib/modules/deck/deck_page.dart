import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'deck_controller.dart';

/// Deck detail page - displays flashcards from Firestore
class DeckPage extends GetView<DeckController> {
  const DeckPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(controller.deckName),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file),
            onPressed: controller.importCardsFromCSV,
            tooltip: 'import_csv'.tr,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: controller.flashcardsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final cards = snapshot.data?.docs ?? [];

          if (cards.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.style_outlined, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'no_cards'.tr,
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'add_card_hint'.tr,
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Study button header
              _buildStudyButtons(context, cards),

              // Card list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cards.length,
                  itemBuilder: (context, index) {
                    final card = cards[index];
                    final data = card.data() as Map<String, dynamic>;
                    return _buildFlashcardItem(context, card.id, data, index);
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.createFlashcard,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStudyButtons(
      BuildContext context, List<QueryDocumentSnapshot> cards) {
    final cardsList = cards
        .map((doc) => {
              'id': doc.id,
              ...(doc.data() as Map<String, dynamic>),
            })
        .toList();
    final allCardIds = cards.map((c) => c.id).toList();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Obx(() {
        final selectedCount = controller.selectedCount;
        final hasSelection = selectedCount > 0;

        return Row(
          children: [
            // Main study button
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => hasSelection
                    ? controller.startStudySelected(cardsList)
                    : controller.startStudy(cardsList),
                icon: Icon(hasSelection ? Icons.star : Icons.play_arrow,
                    size: 20),
                label: Text(
                  hasSelection
                      ? '${'study_selected'.tr} ($selectedCount)'
                      : '${'study_all'.tr} (${cards.length})',
                  style: const TextStyle(fontSize: 14),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  backgroundColor: hasSelection
                      ? Colors.amber[700]
                      : const Color(0xFF667eea),
                ),
              ),
            ),
            // Toggle select all button
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: IconButton(
                onPressed: () {
                  if (hasSelection) {
                    controller.clearSelection();
                  } else {
                    controller.selectAllCards(allCardIds);
                  }
                },
                icon: Icon(
                  hasSelection ? Icons.clear : Icons.checklist,
                  color: hasSelection ? Colors.red[400] : Colors.grey[600],
                  size: 22,
                ),
                tooltip: hasSelection ? 'deselect_all'.tr : 'select_all'.tr,
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildFlashcardItem(
    BuildContext context,
    String cardId,
    Map<String, dynamic> data,
    int index,
  ) {
    final front = data['frontText'] ?? '';
    final back = data['backText'] ?? '';
    final imageBase64 = data['imageBase64'] as String?;
    final options = data['options'] as List<dynamic>?;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        // Star icon for selection - subtle and small
        leading: Obx(() {
          final isSelected = controller.isCardSelected(cardId);
          return GestureDetector(
            onTap: () => controller.toggleCardSelection(cardId),
            child: Icon(
              isSelected ? Icons.star_rounded : Icons.star_outline_rounded,
              color: isSelected ? Colors.amber[600] : Colors.grey[350],
              size: 24,
            ),
          );
        }),
        title: Text(
          front,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageBase64 != null) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(
                  base64Decode(imageBase64),
                  height: 100,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                back,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, color: Colors.black87),
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              controller.editFlashcard(cardId, front, back,
                  imageBase64: imageBase64, options: options);
            } else if (value == 'delete') {
              controller.deleteFlashcard(cardId);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  const Icon(Icons.edit, size: 20),
                  const SizedBox(width: 8),
                  Text('edit'.tr),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  const Icon(Icons.delete, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Text('delete'.tr, style: const TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 30).ms).slideX(begin: 0.1);
  }
}
