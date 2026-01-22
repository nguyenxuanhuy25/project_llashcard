import 'package:get/get.dart';
import '../../data/database/database.dart';
import '../../data/repositories/deck_repository.dart';
import '../../data/repositories/flashcard_repository.dart';
import '../../data/repositories/folder_repository.dart';
import '../../data/repositories/test_result_repository.dart';

/// Service for database initialization and dependency injection
class DatabaseService extends GetxService {
  late final AppDatabase _database;
  late final FolderRepository _folderRepository;
  late final DeckRepository _deckRepository;
  late final FlashcardRepository _flashcardRepository;
  late final TestResultRepository _testResultRepository;

  AppDatabase get database => _database;
  FolderRepository get folderRepository => _folderRepository;
  DeckRepository get deckRepository => _deckRepository;
  FlashcardRepository get flashcardRepository => _flashcardRepository;
  TestResultRepository get testResultRepository => _testResultRepository;

  /// Initialize database and repositories
  Future<DatabaseService> init() async {
    _database = AppDatabase();
    _folderRepository = FolderRepository(_database);
    _deckRepository = DeckRepository(_database);
    _flashcardRepository = FlashcardRepository(_database);
    _testResultRepository = TestResultRepository(_database);
    return this;
  }

  @override
  void onClose() {
    _database.close();
    super.onClose();
  }
}
