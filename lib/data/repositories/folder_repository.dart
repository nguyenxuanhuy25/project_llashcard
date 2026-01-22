import 'package:drift/drift.dart';
import '../database/database.dart';
import '../models/folder_model.dart';

/// Repository for Folder operations
class FolderRepository {
  final AppDatabase _db;

  FolderRepository(this._db);

  /// Watch all folders with counts
  Stream<List<FolderModel>> watchAllFolders() {
    return _db.watchAllFolders().asyncMap((folders) async {
      final result = <FolderModel>[];
      for (final folder in folders) {
        final deckCount = await _db.getDeckCountByFolder(folder.id);
        final cardCount = await _db.getFlashcardCountByFolder(folder.id);
        result.add(_mapToModel(folder, deckCount, cardCount));
      }
      return result;
    });
  }

  /// Get all folders with counts
  Future<List<FolderModel>> getAllFolders() async {
    final folders = await _db.getAllFolders();
    final result = <FolderModel>[];
    for (final folder in folders) {
      final deckCount = await _db.getDeckCountByFolder(folder.id);
      final cardCount = await _db.getFlashcardCountByFolder(folder.id);
      result.add(_mapToModel(folder, deckCount, cardCount));
    }
    return result;
  }

  /// Get folder by id
  Future<FolderModel?> getFolderById(int id) async {
    final folder = await _db.getFolderById(id);
    if (folder == null) return null;
    final deckCount = await _db.getDeckCountByFolder(id);
    final cardCount = await _db.getFlashcardCountByFolder(id);
    return _mapToModel(folder, deckCount, cardCount);
  }

  /// Create a new folder
  Future<int> createFolder({
    required String name,
    String description = '',
    String color = '#6366F1',
    String icon = 'folder',
  }) {
    return _db.insertFolder(FoldersCompanion(
      name: Value(name),
      description: Value(description),
      color: Value(color),
      icon: Value(icon),
    ));
  }

  /// Update an existing folder
  Future<bool> updateFolder(FolderModel folder) {
    return _db.updateFolder(Folder(
      id: folder.id,
      name: folder.name,
      description: folder.description,
      color: folder.color,
      icon: folder.icon,
      createdAt: folder.createdAt,
    ));
  }

  /// Delete a folder
  Future<int> deleteFolder(int id) {
    return _db.deleteFolder(id);
  }

  /// Map database Folder to FolderModel
  FolderModel _mapToModel(Folder folder, int deckCount, int cardCount) {
    return FolderModel(
      id: folder.id,
      name: folder.name,
      description: folder.description,
      color: folder.color,
      icon: folder.icon,
      createdAt: folder.createdAt,
      deckCount: deckCount,
      cardCount: cardCount,
    );
  }
}
