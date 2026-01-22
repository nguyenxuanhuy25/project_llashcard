import 'package:get/get.dart';
import 'study_controller.dart';

/// Binding for Study page
class StudyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StudyController>(() => StudyController());
  }
}
