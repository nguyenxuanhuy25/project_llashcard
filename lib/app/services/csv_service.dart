import 'dart:io';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import '../../data/repositories/deck_repository.dart';
import '../../data/repositories/flashcard_repository.dart';
import 'database_service.dart';

/// Service for CSV import/export operations
class CsvService extends GetxService {
  DeckRepository get _deckRepo => Get.find<DatabaseService>().deckRepository;
  FlashcardRepository get _flashcardRepo =>
      Get.find<DatabaseService>().flashcardRepository;

  /// Import flashcards from CSV file
  /// CSV format: front,back
  Future<ImportResult> importFromCsv() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return ImportResult(success: false, message: 'No file selected');
      }

      final file = File(result.files.single.path!);
      final csvString = await file.readAsString();
      final rows = const CsvToListConverter().convert(csvString);

      if (rows.isEmpty) {
        return ImportResult(success: false, message: 'CSV file is empty');
      }

      // Check if first row is header
      final hasHeader = rows.first.length >= 2 &&
          (rows.first[0].toString().toLowerCase() == 'front' ||
              rows.first[0].toString().toLowerCase() == 'question');

      final dataRows = hasHeader ? rows.skip(1) : rows;

      // Extract deck name from filename
      final fileName = result.files.single.name;
      final deckName = fileName.replaceAll('.csv', '');

      // Create new deck
      final deckId = await _deckRepo.createDeck(
        name: deckName,
        description: 'Imported from $fileName',
      );

      // Import flashcards
      int count = 0;
      for (final row in dataRows) {
        if (row.length >= 2) {
          await _flashcardRepo.createFlashcard(
            deckId: deckId,
            frontText: row[0].toString().trim(),
            backText: row[1].toString().trim(),
          );
          count++;
        }
      }

      return ImportResult(
        success: true,
        message: 'Successfully imported $count cards to "$deckName"',
        deckId: deckId,
        cardCount: count,
      );
    } catch (e) {
      return ImportResult(success: false, message: 'Import failed: $e');
    }
  }

  /// Export deck flashcards to CSV
  Future<ExportResult> exportToCsv(int deckId) async {
    try {
      final deck = await _deckRepo.getDeckById(deckId);
      if (deck == null) {
        return ExportResult(success: false, message: 'Deck not found');
      }

      final cards = await _flashcardRepo.getFlashcardsByDeck(deckId);
      if (cards.isEmpty) {
        return ExportResult(success: false, message: 'No cards to export');
      }

      // Create CSV content
      final rows = [
        ['front', 'back'], // Header
        ...cards.map((c) => [c.frontText, c.backText]),
      ];
      final csvString = const ListToCsvConverter().convert(rows);

      // Save file
      final directory = await getDownloadsDirectory() ??
          await getApplicationDocumentsDirectory();
      final fileName =
          '${deck.name.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.csv';
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(csvString);

      return ExportResult(
        success: true,
        message: 'Exported to ${file.path}',
        filePath: file.path,
        cardCount: cards.length,
      );
    } catch (e) {
      return ExportResult(success: false, message: 'Export failed: $e');
    }
  }
}

/// Result of import operation
class ImportResult {
  final bool success;
  final String message;
  final int? deckId;
  final int? cardCount;

  ImportResult({
    required this.success,
    required this.message,
    this.deckId,
    this.cardCount,
  });
}

/// Result of export operation
class ExportResult {
  final bool success;
  final String message;
  final String? filePath;
  final int? cardCount;

  ExportResult({
    required this.success,
    required this.message,
    this.filePath,
    this.cardCount,
  });
}
