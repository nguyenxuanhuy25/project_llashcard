import 'package:get/get.dart';
import 'classroom_controller.dart';

/// Binding for Classroom pages
class ClassroomBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ClassroomController>(() => ClassroomController());
  }
}
