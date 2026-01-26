import 'package:get/get.dart';
import 'quiz_controller.dart';

/// Binding for Quiz page
class QuizBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<QuizController>(() => QuizController());
  }
}
