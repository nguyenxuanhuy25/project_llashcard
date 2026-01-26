import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../app/services/auth_service.dart';
import '../../app/services/firestore_service.dart';
import '../../app/services/storage_service.dart';
import '../../app/routes/app_routes.dart';
import 'widgets/announcement_post_dialog.dart';

/// Classroom Detail Page - Shows classroom content with tabs
class ClassroomDetailPage extends StatefulWidget {
  const ClassroomDetailPage({super.key});

  @override
  State<ClassroomDetailPage> createState() => _ClassroomDetailPageState();
}

class _ClassroomDetailPageState extends State<ClassroomDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _firestoreService = Get.find<FirestoreService>();
  final _authService = Get.find<AuthService>();

  late String classroomId;
  late String classroomName;
  late String inviteCode;
  late bool isTeacher;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>;
    classroomId = args['id'];
    classroomName = args['name'] ?? 'classrooms'.tr;
    inviteCode = args['inviteCode'] ?? '';
    isTeacher = _authService.isTeacher;
    _tabController = TabController(length: isTeacher ? 5 : 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(classroomName,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            if (isTeacher)
              Text('${'invite_code'.tr}: $inviteCode',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w400)),
          ],
        ),
        actions: [
          if (isTeacher)
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () => _showInviteCode(context),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelPadding: const EdgeInsets.symmetric(horizontal: 16),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          tabs: [
            Tab(text: 'announcements'.tr),
            Tab(text: 'decks'.tr),
            Tab(text: 'exams'.tr),
            Tab(text: 'chat'.tr),
            if (isTeacher) Tab(text: 'scoreboard'.tr),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAnnouncementsTab(),
          _buildDecksTab(),
          _buildExamsTab(),
          _buildChatTab(),
          if (isTeacher) _buildScoreboardTab(),
        ],
      ),
    );
  }

  void _showInviteCode(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: Text('invite_code'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('join_classroom_hint'.tr),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                inviteCode,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 8,
                  color: Colors.blue,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: inviteCode));
              Get.back();
              Get.snackbar('copied'.tr, '${'invite_code'.tr}: $inviteCode');
            },
            child: Text('copied'.tr),
          ),
          ElevatedButton(
            onPressed: () => Get.back(),
            child: Text('close'.tr),
          ),
        ],
      ),
    );
  }

  // =================== ANNOUNCEMENTS TAB ===================
  Widget _buildAnnouncementsTab() {
    return Column(
      children: [
        if (isTeacher)
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: _postAnnouncement,
              icon: const Icon(Icons.add),
              label: Text('post_announcement'.tr),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _firestoreService.getAnnouncements(classroomId),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final announcements = snapshot.data!.docs;
              if (announcements.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.campaign_outlined,
                          size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text('no_announcements'.tr,
                          style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: announcements.length,
                itemBuilder: (context, index) {
                  final doc = announcements[index];
                  final data = doc.data() as Map<String, dynamic>;
                  return _buildAnnouncementCard(doc.id, data, index);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAnnouncementCard(
      String id, Map<String, dynamic> data, int index) {
    final title = data['title'] ?? '';
    final content = data['content'] ?? '';
    final createdByName = data['createdByName'] ?? 'teacher'.tr;
    final avatar = data['createdByAvatar'];
    final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
    final imageUrls = data['imageUrls'] != null
        ? List<String>.from(data['imageUrls'])
        : <String>[];
    final attachments = data['attachments'] != null
        ? List<Map<String, dynamic>>.from(data['attachments'])
        : <Map<String, dynamic>>[];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildAvatar(avatar, createdByName),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(createdByName,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      if (createdAt != null)
                        Text(_formatDate(createdAt),
                            style: TextStyle(
                                color: Colors.grey[500], fontSize: 12)),
                    ],
                  ),
                ),
                if (isTeacher)
                  IconButton(
                    icon: Icon(Icons.delete_outline,
                        color: Colors.grey[400], size: 20),
                    onPressed: () =>
                        _firestoreService.deleteAnnouncement(classroomId, id),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            if (content.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(content, style: TextStyle(color: Colors.grey[700])),
            ],

            // Display images
            if (imageUrls.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildImageGrid(imageUrls),
            ],

            // Display file attachments
            if (attachments.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildAttachmentsList(attachments),
            ],

            const Divider(height: 24),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () =>
                      _showAnnouncementComments(context, id, title),
                  icon: const Icon(Icons.comment_outlined, size: 20),
                  label: Text('chat'.tr),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 50).ms);
  }

  Widget _buildImageGrid(List<String> imageUrls) {
    if (imageUrls.isEmpty) return const SizedBox.shrink();

    if (imageUrls.length == 1) {
      return GestureDetector(
        onTap: () => _viewImages(imageUrls, 0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            imageUrls[0],
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                height: 200,
                color: Colors.grey[200],
                child: const Center(child: CircularProgressIndicator()),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Container(
                height: 200,
                color: Colors.grey[200],
                child: const Icon(Icons.broken_image, size: 48),
              );
            },
          ),
        ),
      );
    }

    // Grid for multiple images
    final displayCount = imageUrls.length > 4 ? 4 : imageUrls.length;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemCount: displayCount,
      itemBuilder: (context, index) {
        final isLast = index == 3 && imageUrls.length > 4;
        return GestureDetector(
          onTap: () => _viewImages(imageUrls, index),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  imageUrls[index],
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: Colors.grey[200],
                      child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[200],
                      child: const Icon(Icons.broken_image),
                    );
                  },
                ),
              ),
              if (isLast)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '+${imageUrls.length - 4}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAttachmentsList(List<Map<String, dynamic>> attachments) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: attachments.map((attachment) {
        final name = attachment['name'] ?? 'File';
        final type = attachment['type'] ?? '';
        final size = attachment['size'] ?? 0;
        final url = attachment['url'] ?? '';

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            dense: true,
            leading: Icon(
              _getFileIcon(type),
              color: Theme.of(context).primaryColor,
            ),
            title: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14),
            ),
            subtitle: Text(
              _formatFileSize(size),
              style: const TextStyle(fontSize: 12),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.download, size: 20),
              onPressed: () => _downloadFile(url, name),
            ),
          ),
        );
      }).toList(),
    );
  }

  IconData _getFileIcon(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      case 'txt':
        return Icons.text_snippet;
      default:
        return Icons.insert_drive_file;
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  void _viewImages(List<String> imageUrls, int initialIndex) {
    // TODO: Implement image viewer using existing FullPhotoViewer
    Get.snackbar('images'.tr, 'Feature coming soon'.tr);
  }

  void _downloadFile(String url, String fileName) {
    // TODO: Implement file download using existing file download utils
    Get.snackbar('download'.tr, 'Feature coming soon'.tr);
  }

  void _showAnnouncementComments(
      BuildContext context, String announcementId, String announcementTitle) {
    final commentController = TextEditingController();

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(16),
          height: Get.height * 0.7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${'chat'.tr}: $announcementTitle',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _firestoreService.getAnnouncementComments(
                      classroomId, announcementId),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final comments = snapshot.data!.docs;
                    if (comments.isEmpty) {
                      return Center(
                        child: Text('no_announcements'.tr,
                            style: TextStyle(color: Colors.grey[500])),
                      );
                    }

                    return ListView.builder(
                      itemCount: comments.length,
                      itemBuilder: (context, index) {
                        final data =
                            comments[index].data() as Map<String, dynamic>;
                        final createdAt =
                            (data['createdAt'] as Timestamp?)?.toDate();

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildAvatar(data['senderAvatar'],
                                  data['senderName'] ?? ''),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          data['senderName'] ?? 'student'.tr,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13),
                                        ),
                                        if (createdAt != null) ...[
                                          const SizedBox(width: 8),
                                          Text(
                                            _formatDate(createdAt),
                                            style: TextStyle(
                                                color: Colors.grey[500],
                                                fontSize: 11),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(data['text'] ?? ''),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const Divider(),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: commentController,
                      decoration: InputDecoration(
                        hintText: 'write_message'.tr,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () {
                      if (commentController.text.trim().isNotEmpty) {
                        _firestoreService.postCommentToAnnouncement(
                          classroomId,
                          announcementId,
                          commentController.text.trim(),
                        );
                        commentController.clear();
                      }
                    },
                    icon: Icon(Icons.send,
                        color: Theme.of(context).colorScheme.primary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> _postAnnouncement() async {
    final result = await Get.dialog<Map<String, dynamic>>(
      const AnnouncementPostDialog(),
    );

    if (result == null) return;

    final title = result['title'] as String;
    final content = result['content'] as String;
    final images = result['images'] as List<File>;
    final files = result['files'] as List<File>;

    // Show loading
    Get.dialog(
      Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text('${'post_announcement'.tr}...'),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );

    try {
      final storageService = Get.find<StorageService>();
      final imageUrls = <String>[];
      final attachments = <Map<String, dynamic>>[];

      // Upload images
      for (final image in images) {
        final url = await storageService.uploadImage(
          image,
          'announcements/$classroomId',
        );
        if (url != null) {
          imageUrls.add(url);
        }
      }

      // Upload files
      for (final file in files) {
        final url = await storageService.uploadFile(
          file,
          'announcements/$classroomId',
        );
        if (url != null) {
          final fileName = file.path.split('/').last.split('\\').last;
          final fileSize = file.lengthSync();
          final extension = fileName.split('.').last.toLowerCase();

          attachments.add({
            'name': fileName,
            'url': url,
            'type': extension,
            'size': fileSize,
          });
        }
      }

      // Post announcement
      await _firestoreService.postAnnouncement(
        classroomId,
        title,
        content,
        imageUrls: imageUrls.isNotEmpty ? imageUrls : null,
        attachments: attachments.isNotEmpty ? attachments : null,
      );

      Get.back(); // Close loading dialog
      Get.snackbar('success'.tr, 'post_announcement'.tr);
    } catch (e) {
      Get.back(); // Close loading dialog
      Get.snackbar('error'.tr, '${'post_announcement'.tr}: $e');
    }
  }

  // =================== DECKS TAB ===================
  Widget _buildDecksTab() {
    return Column(
      children: [
        if (isTeacher)
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: _addDeckToClass,
              icon: const Icon(Icons.add),
              label: Text('add_deck'.tr),
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
            ),
          ),
        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _firestoreService.getClassroomDecks(classroomId),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final decks = snapshot.data!;
              if (decks.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.style_outlined,
                          size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text('no_decks'.tr,
                          style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: decks.length,
                itemBuilder: (context, index) {
                  final deck = decks[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.withAlpha(30)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.indigo.withAlpha(30),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.style,
                            color: Colors.indigo, size: 20),
                      ),
                      title: Text(deck['name'] ?? 'decks'.tr,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (deck['description'] != null &&
                              deck['description'].toString().isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                deck['description'],
                                style: TextStyle(
                                    color: Colors.grey[600], fontSize: 12),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          Text('• ${deck['cardCount'] ?? 0} ${'cards'.tr}',
                              style: TextStyle(
                                  color: Colors.grey[500], fontSize: 12)),
                        ],
                      ),
                      trailing: isTeacher
                          ? PopupMenuButton<String>(
                              icon: Icon(Icons.more_vert,
                                  color: Colors.grey[600], size: 20),
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _editDeckInClass(deck['id'], deck['name'],
                                      deck['description']);
                                } else if (value == 'delete') {
                                  _removeDeckFromClass(deck['id']);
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
                                      const Icon(Icons.delete,
                                          color: Colors.red, size: 20),
                                      const SizedBox(width: 8),
                                      Text('delete'.tr,
                                          style: const TextStyle(
                                              color: Colors.red)),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : const Icon(Icons.chevron_right, color: Colors.grey),
                      onTap: () => Get.toNamed(Routes.DECK_DETAIL, arguments: {
                        'deckId': deck['id'],
                        'deckName': deck['name'],
                      }),
                    ),
                  ).animate().fadeIn(delay: (index * 50).ms);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _addDeckToClass() async {
    // Get all decks
    final snapshot = await _firestoreService.getAllDecks().first;
    final allDecks = snapshot.docs;

    final existingDeckIds =
        (await _firestoreService.getClassroomDecks(classroomId))
            .map((d) => d['id'])
            .toList();

    final availableDecks =
        allDecks.where((d) => !existingDeckIds.contains(d.id)).toList();

    if (availableDecks.isEmpty) {
      Get.snackbar('info'.tr, 'no_decks'.tr);
      return;
    }

    final selected = await Get.dialog<String>(
      AlertDialog(
        title: Text('select_deck'.tr),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: ListView.builder(
            itemCount: availableDecks.length,
            itemBuilder: (context, index) {
              final deck = availableDecks[index];
              final data = deck.data() as Map<String, dynamic>;
              return ListTile(
                leading: const Icon(Icons.style),
                title: Text(data['name'] ?? 'decks'.tr),
                onTap: () => Get.back(result: deck.id),
              );
            },
          ),
        ),
      ),
    );

    if (selected != null) {
      await _firestoreService.addDeckToClassroom(classroomId, selected);
      setState(() {}); // Refresh
      Get.snackbar('success'.tr, 'add_deck_to_class'.tr);
    }
  }

  Future<void> _editDeckInClass(
      String deckId, String currentName, String? currentDescription) async {
    final nameController = TextEditingController(text: currentName);
    final descController =
        TextEditingController(text: currentDescription ?? '');

    final result = await Get.dialog<bool>(
      AlertDialog(
        title: Text('edit_deck'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'deck_name'.tr,
                border: const OutlineInputBorder(),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descController,
              decoration: InputDecoration(
                labelText: 'description_optional'.tr,
                border: const OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('cancel'.tr),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: Text('save'.tr),
          ),
        ],
      ),
    );

    if (result == true && nameController.text.trim().isNotEmpty) {
      // Update deck in Firestore
      await _firestoreService.updateDeck(
        deckId,
        name: nameController.text.trim(),
        description: descController.text.trim(),
      );
      setState(() {}); // Refresh
      Get.snackbar('success'.tr, 'classroom_updated'.tr);
    }
    nameController.dispose();
    descController.dispose();
  }

  Future<void> _removeDeckFromClass(String deckId) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: Text('delete'.tr),
        content: Text('logout_confirm'.tr),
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
      await _firestoreService.removeDeckFromClassroom(classroomId, deckId);
      setState(() {}); // Refresh
      Get.snackbar('success'.tr, 'deleted'.tr);
    }
  }

  // =================== EXAMS TAB ===================
  Widget _buildExamsTab() {
    return Column(
      children: [
        if (isTeacher)
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: _assignExamToClass,
              icon: const Icon(Icons.add),
              label: Text('assign_exam'.tr),
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
            ),
          ),
        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _firestoreService.getClassroomExams(classroomId),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final exams = snapshot.data!;
              if (exams.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.quiz_outlined,
                          size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text('no_exams_in_class'.tr,
                          style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: exams.length,
                itemBuilder: (context, index) {
                  final exam = exams[index];
                  final deadlineStr = exam['deadline'];
                  final deadline =
                      deadlineStr != null ? DateTime.parse(deadlineStr) : null;
                  final isExpired =
                      deadline != null && deadline.isBefore(DateTime.now());

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.withAlpha(30)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: (isExpired ? Colors.grey : Colors.orange)
                              .withAlpha(30),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.quiz,
                          color: isExpired ? Colors.grey : Colors.orange,
                          size: 20,
                        ),
                      ),
                      title: Text(exam['title'] ?? 'exams'.tr,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Show time limit if set
                          if ((exam['timeLimitMinutes'] ?? 0) > 0)
                            Text(
                              '⏱️ ${exam['timeLimitMinutes']} ${'minutes'.tr}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          // Show deadline
                          if (deadline != null)
                            Text(
                              '${'back'.tr}: ${_formatDate(deadline)}',
                              style: TextStyle(
                                fontSize: 12,
                                color:
                                    isExpired ? Colors.red : Colors.grey[600],
                              ),
                            ),
                        ],
                      ),
                      trailing: isTeacher
                          ? PopupMenuButton<String>(
                              icon: Icon(Icons.more_vert,
                                  color: Colors.grey[600], size: 20),
                              onSelected: (value) {
                                if (value == 'view') {
                                  Get.toNamed(
                                    Routes.SUBMISSION,
                                    arguments: {
                                      'examId': exam['id'],
                                      'title': exam['title'],
                                    },
                                  );
                                } else if (value == 'remove') {
                                  _removeExamFromClass(exam['id']);
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'view',
                                  child: Row(
                                    children: [
                                      const Icon(Icons.bar_chart,
                                          size: 20, color: Colors.indigo),
                                      const SizedBox(width: 8),
                                      Text('scoreboard'.tr),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'remove',
                                  child: Row(
                                    children: [
                                      const Icon(Icons.delete,
                                          color: Colors.red, size: 20),
                                      const SizedBox(width: 8),
                                      Text('delete'.tr,
                                          style: const TextStyle(
                                              color: Colors.red)),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : FilledButton(
                              onPressed: isExpired
                                  ? null
                                  : () => Get.toNamed(
                                        Routes.TAKE_EXAM,
                                        arguments: {'examId': exam['id']},
                                      ),
                              style: FilledButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                  isExpired ? 'expired'.tr : 'take_exam'.tr,
                                  style: const TextStyle(fontSize: 12)),
                            ),
                      onTap: isTeacher
                          ? () => Get.toNamed(
                                Routes.SUBMISSION,
                                arguments: {
                                  'examId': exam['id'],
                                  'title': exam['title'],
                                },
                              )
                          : (!isExpired
                              ? () => Get.toNamed(
                                    Routes.TAKE_EXAM,
                                    arguments: {'examId': exam['id']},
                                  )
                              : null),
                    ),
                  ).animate().fadeIn(delay: (index * 50).ms);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _assignExamToClass() async {
    final snapshot = await _firestoreService.getTeacherExams().first;
    final allExams = snapshot.docs;

    if (allExams.isEmpty) {
      Get.snackbar('info'.tr, 'no_exams'.tr);
      return;
    }

    final selected = await Get.dialog<String>(
      AlertDialog(
        title: Text('select_exam'.tr),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: ListView.builder(
            itemCount: allExams.length,
            itemBuilder: (context, index) {
              final exam = allExams[index];
              final data = exam.data() as Map<String, dynamic>;
              return ListTile(
                leading: const Icon(Icons.quiz),
                title: Text(data['title'] ?? 'exams'.tr),
                onTap: () => Get.back(result: exam.id),
              );
            },
          ),
        ),
      ),
    );

    if (selected != null) {
      await _firestoreService.assignExamToClassroom(
          classroomId, selected, null);
      setState(() {}); // Refresh
      Get.snackbar('success'.tr, 'assign_exam'.tr);
    }
  }

  Future<void> _removeExamFromClass(String examId) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: Text('delete'.tr),
        content: Text('logout_confirm'.tr),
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
      await _firestoreService.removeExamFromClassroom(classroomId, examId);
      setState(() {}); // Refresh
      Get.snackbar('success'.tr, 'deleted'.tr);
    }
  }

  // =================== CHAT TAB ===================
  Widget _buildChatTab() {
    final messageController = TextEditingController();

    return Column(
      children: [
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _firestoreService.getMessages(classroomId),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final messages = snapshot.data!.docs;
              if (messages.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_outlined,
                          size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text('chat'.tr,
                          style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final data = messages[index].data() as Map<String, dynamic>;
                  final isMe = data['senderId'] == _authService.uid;
                  return _buildMessageBubble(data, isMe);
                },
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: messageController,
                  decoration: InputDecoration(
                    hintText: 'write_message'.tr,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white),
                  onPressed: () {
                    if (messageController.text.trim().isNotEmpty) {
                      _firestoreService.sendMessage(
                          classroomId, messageController.text.trim());
                      messageController.clear();
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> data, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
        decoration: BoxDecoration(
          color:
              isMe ? Theme.of(context).colorScheme.primary : Colors.grey[200],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isMe)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  data['senderName'] ?? 'student'.tr,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: isMe ? Colors.white70 : Colors.grey[600],
                  ),
                ),
              ),
            Text(
              data['text'] ?? '',
              style: TextStyle(color: isMe ? Colors.white : Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  // =================== SCOREBOARD TAB ===================
  Widget _buildScoreboardTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _firestoreService.getClassroomScoreboard(classroomId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final scoreboard = snapshot.data!;
        if (scoreboard.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.leaderboard_outlined,
                    size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text('no_students'.tr,
                    style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: scoreboard.length,
          itemBuilder: (context, index) {
            final student = scoreboard[index];
            final rank = index + 1;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Stack(
                  children: [
                    _buildAvatar(student['avatarBase64'], student['fullName']),
                    if (rank <= 3)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Text(
                          rank == 1
                              ? '🥇'
                              : rank == 2
                                  ? '🥈'
                                  : '🥉',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                  ],
                ),
                title: Text(student['fullName']),
                subtitle: Text(
                    '${'score'.tr}: ${student['averageScore'].toStringAsFixed(1)}'),
                trailing: Text(
                  '${student['totalScore'].toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
            ).animate().fadeIn(delay: (index * 50).ms);
          },
        );
      },
    );
  }

  // =================== HELPERS ===================
  Widget _buildAvatar(String? avatarBase64, String name) {
    if (avatarBase64 != null && avatarBase64.isNotEmpty) {
      try {
        return CircleAvatar(
            backgroundImage: MemoryImage(base64Decode(avatarBase64)));
      } catch (_) {}
    }
    return CircleAvatar(
      backgroundColor: Colors.indigo.withAlpha(51),
      child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?'),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
