import 'package:get/get.dart';
import '../../app/services/csv_service.dart';
import 'deck_controller.dart';

/// Binding for Deck detail page
class DeckBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CsvService>(() => CsvService());
    Get.lazyPut<DeckController>(() => DeckController());
  }
}
