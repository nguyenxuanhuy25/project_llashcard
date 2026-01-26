import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'test_controller.dart';

/// Test page - typing exam mode
class TestPage extends GetView<TestController> {
  const TestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      onKeyEvent: (event) {
        if (event is KeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.escape) {
            Get.back();
          } else if (event.logicalKey == LogicalKeyboardKey.enter &&
              controller.showAnswer.value) {
            controller.nextCard();
          }
        }
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Theme.of(context).colorScheme.surface,
                Theme.of(context).scaffoldBackgroundColor,
              ],
            ),
          ),
          child: SafeArea(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.isTestComplete.value) {
                return _buildResults(context);
              }

              return Column(
                children: [
                  _buildHeader(context),
                  Expanded(child: _buildTestCard(context)),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 500;

    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.close),
            tooltip: 'Thoát',
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.deepOrange.withAlpha(51),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.edit_note, size: 16, color: Colors.deepOrange),
                const SizedBox(width: 4),
                Text(
                  isMobile ? 'Test' : 'Kiểm tra',
                  style: const TextStyle(
                    color: Colors.deepOrange,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Obx(() {
              final deck = controller.deck.value;
              return Text(
                deck?.name ?? '',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              );
            }),
          ),
          // Timer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.orange.withAlpha(51),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer, size: 14, color: Colors.orange),
                const SizedBox(width: 4),
                Obx(() => Text(
                      controller.formattedTime,
                      style: const TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Progress
          Obx(() => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withAlpha(51),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '${controller.currentIndex.value + 1}/${controller.testCards.length}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              )),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _buildTestCard(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 500;

    return Obx(() {
      final card = controller.currentCard;
      if (card == null) {
        return Center(child: Text('no_cards_err'.tr));
      }

      return SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: controller.progress,
                    minHeight: 8,
                    backgroundColor: Colors.white12,
                  ),
                ),
                SizedBox(height: isMobile ? 24 : 40),

                // Question card
                Card(
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(isMobile ? 20 : 32),
                    child: Column(
                      children: [
                        Text(
                          'Nghĩa của từ:',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withAlpha(153),
                                  ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          card.frontText,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ).animate().fadeIn().slideY(begin: -0.1),

                const SizedBox(height: 24),

                // Answer input or result
                if (!controller.showAnswer.value)
                  _buildAnswerInput(context)
                else
                  _buildAnswerResult(context),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildAnswerInput(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: controller.answerController,
          autofocus: true,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18),
          decoration: InputDecoration(
            hintText: 'Nhập đáp án của bạn...',
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          ),
          onSubmitted: (_) => controller.checkAnswer(),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: controller.skipCard,
                icon: const Icon(Icons.skip_next),
                label: Text('skip'.tr),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: controller.checkAnswer,
                icon: const Icon(Icons.check),
                label: Text('check'.tr),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 100.ms);
  }

  Widget _buildAnswerResult(BuildContext context) {
    final isCorrect = controller.results[controller.currentIndex.value];
    final userAnswer = controller.userAnswers[controller.currentIndex.value];
    final correctAnswer = controller.currentCard!.backText;

    return Column(
      children: [
        // Result indicator
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isCorrect
                ? Colors.green.withAlpha(51)
                : Colors.red.withAlpha(51),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCorrect ? Colors.green : Colors.red,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(
                isCorrect ? Icons.check_circle : Icons.cancel,
                size: 48,
                color: isCorrect ? Colors.green : Colors.red,
              ),
              const SizedBox(height: 12),
              Text(
                isCorrect ? 'Chính xác!' : 'Chưa đúng',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isCorrect ? Colors.green : Colors.red,
                ),
              ),
              if (!isCorrect && userAnswer.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Bạn trả lời: $userAnswer',
                  style: TextStyle(
                    color:
                        Theme.of(context).colorScheme.onSurface.withAlpha(178),
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                'Đáp án đúng:',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                correctAnswer,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ).animate().scale(begin: const Offset(0.8, 0.8)),

        const SizedBox(height: 24),

        // Next button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: controller.nextCard,
            icon: Icon(
              controller.currentIndex.value < controller.testCards.length - 1
                  ? Icons.arrow_forward
                  : Icons.done_all,
            ),
            label: Text(
              controller.currentIndex.value < controller.testCards.length - 1
                  ? 'Câu tiếp theo'
                  : 'Xem kết quả',
            ),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    ).animate().fadeIn();
  }

  Widget _buildResults(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 500;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 20 : 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            children: [
              // Result icon
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: _getScoreColor(controller.scorePercent).withAlpha(51),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getScoreIcon(controller.scorePercent),
                  size: 64,
                  color: _getScoreColor(controller.scorePercent),
                ),
              ).animate().scale(),

              const SizedBox(height: 24),

              Text(
                'Hoàn thành!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),

              const SizedBox(height: 8),

              Obx(() => Text(
                    controller.deck.value?.name ?? '',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withAlpha(153),
                        ),
                  )),

              const SizedBox(height: 32),

              // Score card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        '${controller.scorePercent.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: _getScoreColor(controller.scorePercent),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _getScoreMessage(controller.scorePercent),
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatColumn(
                            context,
                            icon: Icons.check_circle,
                            value: '${controller.correctCount}',
                            label: 'Đúng',
                            color: Colors.green,
                          ),
                          _buildStatColumn(
                            context,
                            icon: Icons.cancel,
                            value: '${controller.incorrectCount}',
                            label: 'Sai',
                            color: Colors.red,
                          ),
                          _buildStatColumn(
                            context,
                            icon: Icons.timer,
                            value: controller.formattedTime,
                            label: 'Thời gian',
                            color: Colors.orange,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: 200.ms),

              const SizedBox(height: 32),

              // Action buttons
              if (controller.wrongAnswers.isNotEmpty)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: controller.studyWrongAnswers,
                    icon: const Icon(Icons.refresh),
                    label: Text('review_wrong'.trParams(
                        {'count': controller.incorrectCount.toString()})),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ).animate().fadeIn(delay: 300.ms),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: controller.restart,
                  icon: const Icon(Icons.replay),
                  label: Text('retake_test'.tr),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ).animate().fadeIn(delay: 400.ms),

              const SizedBox(height: 12),

              TextButton(
                onPressed: controller.goBack,
                child: Text('back'.tr),
              ).animate().fadeIn(delay: 500.ms),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatColumn(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  IconData _getScoreIcon(double score) {
    if (score >= 80) return Icons.emoji_events;
    if (score >= 60) return Icons.thumb_up;
    return Icons.sentiment_dissatisfied;
  }

  String _getScoreMessage(double score) {
    if (score >= 90) return 'Xuất sắc! Bạn đã thuộc rất tốt!';
    if (score >= 80) return 'Giỏi lắm! Tiếp tục phát huy!';
    if (score >= 70) return 'Khá tốt! Cố gắng thêm nhé!';
    if (score >= 60) return 'Được rồi! Hãy ôn lại những từ sai!';
    return 'Cần cố gắng thêm! Ôn lại và thử lại nhé!';
  }
}
