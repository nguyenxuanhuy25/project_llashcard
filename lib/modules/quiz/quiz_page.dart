import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'quiz_controller.dart';

/// Quiz page - multiple choice questions
class QuizPage extends GetView<QuizController> {
  const QuizPage({super.key});

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      onKeyEvent: (event) {
        if (event is KeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.escape) {
            Get.back();
          } else if (event.logicalKey == LogicalKeyboardKey.digit1) {
            controller.selectAnswer(0);
          } else if (event.logicalKey == LogicalKeyboardKey.digit2) {
            controller.selectAnswer(1);
          } else if (event.logicalKey == LogicalKeyboardKey.digit3) {
            controller.selectAnswer(2);
          } else if (event.logicalKey == LogicalKeyboardKey.digit4) {
            controller.selectAnswer(3);
          } else if (event.logicalKey == LogicalKeyboardKey.space ||
              event.logicalKey == LogicalKeyboardKey.enter) {
            if (controller.showResult.value) {
              controller.nextQuestion();
            }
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
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(child: _buildContent(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.close),
            tooltip: 'Thoát (Esc)',
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Obx(() {
              final deck = controller.deck.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue.withAlpha(51),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.quiz, size: 16, color: Colors.blue),
                            SizedBox(width: 6),
                            Text(
                              'Quiz',
                              style: TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        deck?.name ?? 'Quiz',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Câu ${controller.currentIndex.value + 1}/${controller.cards.length}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              );
            }),
          ),
          // Score
          Obx(() => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.green.withAlpha(51),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle,
                        size: 18, color: Colors.green),
                    const SizedBox(width: 8),
                    Text(
                      '${controller.score.value}/${controller.totalAnswered.value}',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _buildContent(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.cards.isEmpty) {
        return Center(
          child: Text(
            'Không có thẻ để quiz',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        );
      }

      return Column(
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: controller.progress,
            backgroundColor: Colors.white12,
            valueColor: const AlwaysStoppedAnimation(Colors.blue),
          ),
          // Question & Options
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  _buildQuestionCard(context),
                  const SizedBox(height: 32),
                  _buildOptions(context),
                  const SizedBox(height: 24),
                  _buildNextButton(context),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildQuestionCard(BuildContext context) {
    return Obx(() {
      final card = controller.currentCard;
      if (card == null) return const SizedBox();

      return Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 700),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF667eea).withAlpha(38),
              const Color(0xFF764ba2).withAlpha(25),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF667eea).withAlpha(76),
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF667eea).withAlpha(51),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'CÂU HỎI',
                style: TextStyle(
                  color: Color(0xFF667eea),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 1,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              card.frontText,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ).animate().fadeIn().scale(begin: const Offset(0.95, 0.95));
    });
  }

  Widget _buildOptions(BuildContext context) {
    return Obx(() {
      final options = controller.currentOptions;
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chọn đáp án đúng:',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white70,
                  ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 2.5,
              ),
              itemCount: options.length,
              itemBuilder: (context, index) {
                return _buildOptionButton(context, index, options[index]);
              },
            ),
          ],
        ),
      );
    });
  }

  Widget _buildOptionButton(BuildContext context, int index, String text) {
    return Obx(() {
      final isSelected = controller.selectedAnswer.value == index;
      final showResult = controller.showResult.value;
      final isCorrect = controller.correctAnswerIndex == index;

      Color bgColor = Theme.of(context).colorScheme.surfaceContainerHigh;
      Color borderColor = Colors.white24;
      Color textColor = Colors.white;

      if (showResult) {
        if (isCorrect) {
          bgColor = Colors.green.withAlpha(51);
          borderColor = Colors.green;
          textColor = Colors.green;
        } else if (isSelected && !isCorrect) {
          bgColor = Colors.red.withAlpha(51);
          borderColor = Colors.red;
          textColor = Colors.red;
        }
      } else if (isSelected) {
        bgColor = Colors.blue.withAlpha(51);
        borderColor = Colors.blue;
      }

      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: showResult ? null : () => controller.selectAnswer(index),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor, width: 2),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: borderColor.withAlpha(76),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (showResult && isCorrect)
                  const Icon(Icons.check_circle, color: Colors.green),
                if (showResult && isSelected && !isCorrect)
                  const Icon(Icons.cancel, color: Colors.red),
              ],
            ),
          ),
        ),
      )
          .animate(delay: Duration(milliseconds: 50 * index))
          .fadeIn()
          .slideY(begin: 0.1);
    });
  }

  Widget _buildNextButton(BuildContext context) {
    return Obx(() {
      if (!controller.showResult.value) {
        return const SizedBox(height: 56);
      }

      return Column(
        children: [
          Text(
            controller.isCorrect ? 'Chính xác! ✓' : 'Sai rồi! ✗',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: controller.isCorrect ? Colors.green : Colors.red,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: controller.nextQuestion,
            icon: const Icon(Icons.arrow_forward),
            label: Text(
              controller.currentIndex.value < controller.cards.length - 1
                  ? 'Câu tiếp theo (Space)'
                  : 'Xem kết quả',
            ),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
          ),
        ],
      ).animate().fadeIn().slideY(begin: 0.2);
    });
  }
}
