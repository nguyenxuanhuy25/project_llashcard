import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../app/services/firestore_service.dart';
import '../../app/routes/app_routes.dart';
import 'exam_controller.dart';

/// Page to create exam from a Firestore deck
class CreateExamPage extends GetView<ExamController> {
  const CreateExamPage({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = Get.find<FirestoreService>();
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final selectedDeckId = RxnString(null);
    final isLoading = false.obs;
    final timeLimitMinutes = 0.obs; // 0 = no limit
    final shuffleQuestions = true.obs;
    final shuffleOptions = true.obs;

    return Scaffold(
      appBar: AppBar(
        title: Text('create_exam'.tr),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreService.getAllDecks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final decks = snapshot.data?.docs ?? [];
          if (decks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.folder_off, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'no_decks'.tr,
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'create_deck_before_exam'.tr,
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => Get.offAllNamed(Routes.HOME),
                    icon: const Icon(Icons.add),
                    label: Text('create_deck'.tr),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Title
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'exam_title'.tr,
                    hintText: 'exam_title_hint'.tr,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ).animate().fadeIn().slideY(begin: 0.1),
                const SizedBox(height: 16),

                // Description
                TextField(
                  controller: descController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'description_optional'.tr,
                    hintText: 'exam_desc_hint'.tr,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
                const SizedBox(height: 24),

                // Time limit
                Text(
                  '⏱️ ${'time_limit'.tr}:',
                  style: Theme.of(context).textTheme.titleMedium,
                ).animate().fadeIn(delay: 150.ms),
                const SizedBox(height: 12),
                Obx(() => Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [0, 5, 10, 15, 30, 45, 60].map((minutes) {
                        final isSelected = timeLimitMinutes.value == minutes;
                        return ChoiceChip(
                          label: Text(minutes == 0
                              ? 'no_limit'.tr
                              : '$minutes ${'minutes'.tr}'),
                          selected: isSelected,
                          onSelected: (_) => timeLimitMinutes.value = minutes,
                        );
                      }).toList(),
                    )).animate().fadeIn(delay: 200.ms),
                const SizedBox(height: 24),

                // Shuffle options
                Text(
                  '🔀 ${'shuffle'.tr}:',
                  style: Theme.of(context).textTheme.titleMedium,
                ).animate().fadeIn(delay: 250.ms),
                const SizedBox(height: 8),
                Obx(() => Column(
                      children: [
                        SwitchListTile(
                          title: Text('shuffle_questions'.tr),
                          subtitle: Text('shuffle_questions_subtitle'.tr),
                          value: shuffleQuestions.value,
                          onChanged: (v) => shuffleQuestions.value = v,
                        ),
                        SwitchListTile(
                          title: Text('shuffle_options'.tr),
                          subtitle: Text('shuffle_options_subtitle'.tr),
                          value: shuffleOptions.value,
                          onChanged: (v) => shuffleOptions.value = v,
                        ),
                      ],
                    )).animate().fadeIn(delay: 300.ms),
                const SizedBox(height: 24),

                // Select deck
                Text(
                  'select_deck_label'.tr,
                  style: Theme.of(context).textTheme.titleMedium,
                ).animate().fadeIn(delay: 350.ms),
                const SizedBox(height: 12),

                Obx(() => Column(
                      children: decks.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final isSelected = selectedDeckId.value == doc.id;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          color: isSelected
                              ? Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withAlpha(30)
                              : null,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: ListTile(
                            leading: Icon(
                              Icons.style,
                              color: isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : null,
                            ),
                            title: Text(data['name'] ?? 'Bài học'),
                            subtitle: Text(
                              (data['description']?.isNotEmpty ?? false)
                                  ? data['description']
                                  : '${data['cardCount'] ?? 0} ${'cards'.tr}',
                            ),
                            trailing: isSelected
                                ? Icon(Icons.check_circle,
                                    color:
                                        Theme.of(context).colorScheme.primary)
                                : null,
                            onTap: () {
                              selectedDeckId.value = doc.id;
                              controller.loadFlashcardsFromDeck(doc.id);
                            },
                          ),
                        );
                      }).toList(),
                    )).animate().fadeIn(delay: 300.ms),

                const SizedBox(height: 24),

                // Card count
                Obx(() {
                  if (controller.flashcards.isNotEmpty) {
                    return Card(
                      color: Colors.green.withAlpha(30),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle, color: Colors.green),
                            const SizedBox(width: 12),
                            Text(
                              '${controller.flashcards.length} ${'questions_will_be_created'.tr}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),

                const SizedBox(height: 32),

                // Create button
                Obx(() => ElevatedButton(
                      onPressed: isLoading.value ||
                              selectedDeckId.value == null ||
                              titleController.text.isEmpty
                          ? null
                          : () async {
                              isLoading.value = true;
                              final examId = await controller.createExam(
                                title: titleController.text.trim(),
                                description: descController.text.trim(),
                                deckId: selectedDeckId.value!,
                                timeLimitMinutes: timeLimitMinutes.value,
                                shuffleQuestions: shuffleQuestions.value,
                                shuffleOptions: shuffleOptions.value,
                              );
                              isLoading.value = false;

                              if (examId != null) {
                                Get.back();
                                Get.snackbar(
                                  'success'.tr,
                                  'exam_created_success'.tr,
                                  snackPosition: SnackPosition.TOP,
                                  backgroundColor: Colors.green.withAlpha(200),
                                  colorText: Colors.white,
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: isLoading.value
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text('create_exam'.tr,
                              style: const TextStyle(fontSize: 16)),
                    )).animate().fadeIn(delay: 400.ms),
              ],
            ),
          );
        },
      ),
    );
  }
}
