import 'package:get/get.dart';
import 'package:mobile/app/services/failures.dart';

/// Base controller with common state management
abstract class BaseController extends GetxController {
  // State management
  final _isLoading = false.obs;
  final _error = Rx<Failure?>(null);
  final _isEmpty = false.obs;

  bool get isLoading => _isLoading.value;
  Failure? get error => _error.value;
  bool get isEmpty => _isEmpty.value;
  bool get hasError => _error.value != null;
  bool get isSuccess => !isLoading && !hasError && !isEmpty;

  /// Set loading state
  void setLoading(bool loading) {
    _isLoading.value = loading;
    if (loading) {
      _error.value = null;
      _isEmpty.value = false;
    }
  }

  /// Set error state
  void setError(Failure failure) {
    _isLoading.value = false;
    _error.value = failure;
    _isEmpty.value = false;
  }

  /// Set empty state
  void setEmpty(bool empty) {
    _isLoading.value = false;
    _error.value = null;
    _isEmpty.value = empty;
  }

  /// Set success state
  void setSuccess() {
    _isLoading.value = false;
    _error.value = null;
    _isEmpty.value = false;
  }

  /// Clear all states
  void clearStates() {
    _isLoading.value = false;
    _error.value = null;
    _isEmpty.value = false;
  }

  /// Retry logic (to be implemented by child controllers)
  void retry();
}
