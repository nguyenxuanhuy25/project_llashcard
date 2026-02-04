import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../app/routes/app_routes.dart';
import '../../app/services/auth_service.dart';
import 'home_controller.dart';

/// Home page - displays decks from Firestore
class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Get.find<AuthService>();

    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      onKeyEvent: (event) {
        if (event is KeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.keyN &&
              HardwareKeyboard.instance.isControlPressed) {
            controller.createDeck();
          }
        }
      },
      child: Scaffold(
        key: controller.scaffoldKey,
        drawer: _buildDrawer(context, authService),
        body: _buildMainContent(context),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: controller.createDeck,
          icon: const Icon(Icons.add),
          label: Text('add_deck'.tr),
          backgroundColor: const Color(0xFF667eea),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, AuthService authService) {
    return Drawer(
      width: 280,
      child: SafeArea(
        child: Container(
          color: Theme.of(context).colorScheme.surface,
          child: Column(
            children: [
              // Logo header
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.style_rounded,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'app_name'.tr,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Obx(() => Text(
                                authService.isTeacher
                                    ? 'teacher'.tr
                                    : 'student'.tr,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              )),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // Menu items
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Create deck button
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          controller.createDeck();
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: Text('add_deck'.tr),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(42),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Exam button
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          Get.toNamed(Routes.EXAM_LIST);
                        },
                        icon: const Icon(Icons.quiz, size: 18),
                        label: Text('exams'.tr),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(42),
                          backgroundColor: Colors.deepOrange,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Classroom button
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          Get.toNamed(Routes.CLASSROOM_LIST);
                        },
                        icon: const Icon(Icons.school, size: 18),
                        label: Text('classrooms'.tr),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(42),
                          backgroundColor: Colors.indigo,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Import CSV button
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          controller.importDeckFromCSV();
                        },
                        icon: const Icon(Icons.upload_file, size: 18),
                        label: Text('import_csv'.tr),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(42),
                          backgroundColor: Colors.teal,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),

                      // Settings
                      ListTile(
                        leading: const Icon(Icons.settings),
                        title: Text('settings'.tr),
                        onTap: () {
                          Navigator.of(context).pop();
                          Get.toNamed(Routes.SETTINGS);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent(BuildContext context) {
    return Column(
      children: [
        // Header
        _buildHeader(context),

        // Deck list
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: controller.decksStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.folder_open,
                          size: 80, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'no_decks'.tr,
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'add_deck_hint'.tr,
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    ],
                  ),
                );
              }

              final decks = snapshot.data!.docs;
              return _buildDeckGrid(context, decks);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 16,
        right: 16,
        bottom: 16,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(30),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: controller.openDrawer,
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(50),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.style_rounded, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'app_name'.tr,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeckGrid(
      BuildContext context, List<QueryDocumentSnapshot> decks) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth < 600 ? 1 : (screenWidth < 900 ? 2 : 3);

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 2.5,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: decks.length,
      itemBuilder: (context, index) {
        final deck = decks[index];
        final data = deck.data() as Map<String, dynamic>;
        return _buildDeckCard(context, deck.id, data, index);
      },
    );
  }

  Widget _buildDeckCard(
    BuildContext context,
    String deckId,
    Map<String, dynamic> data,
    int index,
  ) {
    final name = data['name'] ?? 'decks'.tr;
    final description = data['description'] ?? '';
    final cardCount = data['cardCount'] ?? 0;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => controller.openDeck(deckId, name),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.style, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (description.isNotEmpty)
                      Text(
                        description,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    Text(
                      '$cardCount ${'cards'.tr}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'delete') {
                    controller.deleteDeck(deckId, name);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        const Icon(Icons.delete, color: Colors.red, size: 20),
                        const SizedBox(width: 8),
                        Text('delete'.tr,
                            style: const TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1);
  }
}
