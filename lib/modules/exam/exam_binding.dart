import 'package:get/get.dart';
import 'exam_controller.dart';

/// Binding for Exam pages
class ExamBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ExamController>(() => ExamController());
  }
}
