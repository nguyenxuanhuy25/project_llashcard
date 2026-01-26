import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'match_controller.dart';

/// Match page - card matching game
class MatchPage extends GetView<MatchController> {
  const MatchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      onKeyEvent: (event) {
        if (event is KeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.escape) {
            Get.back();
          } else if (event.logicalKey == LogicalKeyboardKey.keyR) {
            controller.restart();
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
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 500;

    return SafeArea(
      child: Container(
        padding: EdgeInsets.all(isMobile ? 8 : 16),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close),
                  tooltip: 'Thoát (Esc)',
                ),
                if (!isMobile) const SizedBox(width: 8),
                // Title badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.purple.withAlpha(51),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.grid_view,
                          size: 14, color: Colors.purple),
                      const SizedBox(width: 4),
                      Text(
                        isMobile ? 'Ghép' : 'Ghép thẻ',
                        style: const TextStyle(
                          color: Colors.purple,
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
                      deck?.name ?? 'Match',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    );
                  }),
                ),
                // Stats - simplified for mobile
                Obx(() => _buildStatChip(
                      icon: Icons.check_circle,
                      value:
                          '${controller.pairsFound}/${controller.totalPairs}',
                      color: Colors.green,
                    )),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: controller.restart,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Chơi lại (R)',
                  iconSize: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn();
  }

  Widget _buildStatChip({
    required IconData icon,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 500;

    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.tiles.isEmpty) {
        return Center(
          child: Text(
            'Không có thẻ để ghép',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        );
      }

      return SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 12 : 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: _buildGrid(context),
          ),
        ),
      );
    });
  }

  Widget _buildGrid(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 500;

    return Obx(() {
      final tiles = controller.tiles;
      // 2 columns on mobile, 3-4 on larger screens
      final crossAxisCount = isMobile ? 2 : (tiles.length <= 6 ? 3 : 4);

      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: isMobile ? 8 : 16,
          crossAxisSpacing: isMobile ? 8 : 16,
          childAspectRatio: isMobile ? 1.3 : 1.5,
        ),
        itemCount: tiles.length,
        itemBuilder: (context, index) {
          final tile = tiles[index];
          return _buildTile(context, tile, index);
        },
      );
    });
  }

  Widget _buildTile(BuildContext context, MatchTile tile, int index) {
    return Obx(() {
      final isSelected = controller.isTileSelected(tile.id);
      final isMatched = controller.isTileMatched(tile.cardId);

      // Gradient based on whether it's front or back
      final gradient = tile.isFront
          ? [const Color(0xFF667eea), const Color(0xFF764ba2)]
          : [const Color(0xFF11998e), const Color(0xFF38ef7d)];

      return GestureDetector(
        onTap: isMatched ? null : () => controller.selectTile(tile.id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            gradient: isMatched
                ? LinearGradient(
                    colors: [Colors.grey.shade800, Colors.grey.shade700],
                  )
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isSelected
                        ? gradient
                        : gradient.map((c) => c.withOpacity(0.3)).toList(),
                  ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? gradient[0]
                  : isMatched
                      ? Colors.green
                      : Colors.white24,
              width: isSelected || isMatched ? 3 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: gradient[0].withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                tile.text,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isMatched ? Colors.grey : Colors.white,
                  decoration: isMatched ? TextDecoration.lineThrough : null,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ).animate(delay: Duration(milliseconds: 30 * index)).fadeIn().scale(
            begin: const Offset(0.8, 0.8),
          );
    });
  }
}
