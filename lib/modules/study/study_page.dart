import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:convert';
import 'package:get/get.dart';
import '../../data/models/flashcard_model.dart';
import 'study_controller.dart';

class StudyPage extends GetView<StudyController> {
  const StudyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      onKeyEvent: (event) {
        if (event is KeyDownEvent) {
          switch (event.logicalKey) {
            case LogicalKeyboardKey.space:
              controller.flipCard();
              break;
            case LogicalKeyboardKey.arrowRight:
              controller.nextCard();
              break;
            case LogicalKeyboardKey.arrowLeft:
              controller.previousCard();
              break;
            case LogicalKeyboardKey.digit1:
              controller.rateCard(CardDifficulty.hard);
              break;
            case LogicalKeyboardKey.digit2:
              controller.rateCard(CardDifficulty.medium);
              break;
            case LogicalKeyboardKey.digit3:
              controller.rateCard(CardDifficulty.easy);
              break;
            case LogicalKeyboardKey.escape:
              Get.back();
              break;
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
                Theme.of(context).colorScheme.surfaceContainerLowest,
              ],
            ),
          ),
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(child: _buildContent(context)),
              _buildControls(context),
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
            tooltip: 'exit_esc'.tr,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Obx(() {
              final deck = controller.deck.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    deck?.name ?? 'study_session'.tr,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    '${controller.currentIndex.value + 1} / ${controller.cards.length}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              );
            }),
          ),
          Obx(() => Row(
                children: [
                  IconButton(
                    onPressed: controller.shuffleCards,
                    icon: Icon(
                      Icons.shuffle,
                      color: controller.isShuffled.value
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    tooltip: 'shuffle_tooltip'.tr,
                  ),
                  IconButton(
                    onPressed: controller.toggleAutoPlay,
                    icon: Icon(
                      controller.isAutoPlaying.value
                          ? Icons.pause
                          : Icons.play_arrow,
                      color: controller.isAutoPlaying.value
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    tooltip: controller.isAutoPlaying.value
                        ? 'pause_tooltip'.tr
                        : 'auto_play_tooltip'.tr,
                  ),
                  IconButton(
                    onPressed: controller.restartSession,
                    icon: const Icon(Icons.refresh),
                    tooltip: 'restart_tooltip'.tr,
                  ),
                ],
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
        return _buildEmptyState(context);
      }

      return Column(
        children: [
          Obx(() => LinearProgressIndicator(
                value: controller.progress,
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation(
                    Theme.of(context).colorScheme.primary),
              )),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: _buildFlipCard(context),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Text(
        'no_cards_to_study'.tr,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    );
  }

  Widget _buildFlipCard(BuildContext context) {
    return Obx(() {
      final card = controller.currentCard;
      if (card == null) return const SizedBox();

      return GestureDetector(
        onTap: controller.flipCard,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (child, animation) {
              final rotateAnim =
                  Tween(begin: math.pi / 2, end: 0.0).animate(animation);
              return AnimatedBuilder(
                animation: rotateAnim,
                child: child,
                builder: (context, child) {
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(rotateAnim.value),
                    child: child,
                  );
                },
              );
            },
            child: controller.isFlipped.value
                ? _buildCardFace(
                    context,
                    key: const ValueKey('back'),
                    text: card.backText,
                    label: 'answer_label_caps'.tr,
                    isBack: true,
                    imageBase64: card.imageBase64,
                    options: card.options,
                  )
                : _buildCardFace(
                    context,
                    key: const ValueKey('front'),
                    text: card.frontText,
                    label: 'question_label_caps'.tr,
                    isBack: false,
                    imageBase64: card.imageBase64,
                  ),
          ),
        ),
      );
    });
  }

  Widget _buildCardFace(
    BuildContext context, {
    required Key key,
    required String text,
    required String label,
    required bool isBack,
    String? imageBase64,
    List<String>? options,
  }) {
    final gradient = isBack
        ? [const Color(0xFF667eea), const Color(0xFF764ba2)]
        : [const Color(0xFF11998e), const Color(0xFF38ef7d)];

    return Container(
      key: key,
      constraints: const BoxConstraints(maxWidth: 700),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient.map((c) => c.withOpacity(0.15)).toList(),
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: gradient[0].withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withOpacity(0.2),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background decoration
          Positioned(
            right: -50,
            bottom: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: gradient),
                shape: BoxShape.circle,
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                  begin: const Offset(0.8, 0.8),
                  end: const Offset(1.1, 1.1),
                  duration: const Duration(seconds: 4),
                ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Label
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: gradient),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Text and Image
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (imageBase64 != null) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.memory(
                                base64Decode(imageBase64),
                                height: 200,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                          SelectableText(
                            text,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Hint
                if (!isBack)
                  Text(
                    'flip_hint'.tr,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.5),
                        ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Obx(() => IconButton.filled(
                    onPressed: controller.currentIndex.value > 0
                        ? controller.previousCard
                        : null,
                    icon: const Icon(Icons.arrow_back),
                    tooltip: 'prev_hint'.tr,
                    iconSize: 28,
                  )),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: controller.flipCard,
                icon: const Icon(Icons.flip),
                label: Text('flip_card'.tr),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
              ),
              const SizedBox(width: 16),
              Obx(() => IconButton.filled(
                    onPressed: controller.currentIndex.value <
                            controller.cards.length - 1
                        ? controller.nextCard
                        : null,
                    icon: const Icon(Icons.arrow_forward),
                    tooltip: 'next_hint'.tr,
                    iconSize: 28,
                  )),
            ],
          ),
          const SizedBox(height: 24),
          // Rating buttons (only show when flipped)
          Obx(() {
            if (!controller.isFlipped.value) {
              return const SizedBox(height: 56);
            }
            return Column(
              children: [
                Text(
                  'rate_prompt'.tr,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildRatingButton(
                      context,
                      label: 'hard'.tr,
                      shortcut: '1',
                      color: Colors.red,
                      onPressed: () => controller.rateCard(CardDifficulty.hard),
                    ),
                    const SizedBox(width: 16),
                    _buildRatingButton(
                      context,
                      label: 'medium'.tr,
                      shortcut: '2',
                      color: Colors.orange,
                      onPressed: () =>
                          controller.rateCard(CardDifficulty.medium),
                    ),
                    const SizedBox(width: 16),
                    _buildRatingButton(
                      context,
                      label: 'easy'.tr,
                      shortcut: '3',
                      color: Colors.green,
                      onPressed: () => controller.rateCard(CardDifficulty.easy),
                    ),
                  ],
                ),
              ],
            ).animate().fadeIn().slideY(begin: 0.2);
          }),
        ],
      ),
    );
  }

  Widget _buildRatingButton(
    BuildContext context, {
    required String label,
    required String shortcut,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.1),
        foregroundColor: color,
        side: BorderSide(color: color.withOpacity(0.3)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(
            '($shortcut)',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// AnimatedBuilder for rotation animation
class AnimatedBuilder extends AnimatedWidget {
  final Widget? child;
  final Widget Function(BuildContext, Widget?) builder;

  const AnimatedBuilder({
    super.key,
    required Animation<double> animation,
    this.child,
    required this.builder,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) {
    return builder(context, child);
  }
}
