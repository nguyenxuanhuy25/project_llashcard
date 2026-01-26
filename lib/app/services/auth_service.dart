import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

/// Service for Firebase Authentication
class AuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Current user reactive
  final Rx<User?> currentUser = Rx<User?>(null);

  // User data from Firestore
  final Rx<Map<String, dynamic>?> userData = Rx<Map<String, dynamic>?>(null);

  @override
  void onInit() {
    super.onInit();
    currentUser.bindStream(_auth.authStateChanges());
    ever(currentUser, _loadUserData);
  }

  // Load user data from Firestore when auth state changes
  Future<void> _loadUserData(User? user) async {
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      userData.value = doc.data();
    } else {
      userData.value = null;
    }
  }

  // Get current user ID
  String? get uid => currentUser.value?.uid;

  // Check if user is teacher
  bool get isTeacher => userData.value?['role'] == 'teacher';

  // Check if user is student
  bool get isStudent => userData.value?['role'] == 'student';

  // Get user full name
  String get fullName => userData.value?['fullName'] ?? 'User';

  /// Register with email and password
  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    required String role, // 'teacher' or 'student'
  }) async {
    try {
      // Create auth user
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save user data to Firestore
      await _firestore.collection('users').doc(credential.user!.uid).set({
        'email': email,
        'fullName': fullName,
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      Get.snackbar(
        'Đăng ký thất bại',
        e.toString(),
        snackPosition: SnackPosition.TOP,
      );
      return false;
    }
  }

  /// Login with email and password
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Đăng nhập thất bại',
        e.toString(),
        snackPosition: SnackPosition.TOP,
      );
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// Update user profile
  Future<bool> updateProfile({
    String? fullName,
    String? avatarBase64,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (fullName != null) data['fullName'] = fullName;
      if (avatarBase64 != null) data['avatarBase64'] = avatarBase64;

      // Use set with merge to create doc if not exists
      await _firestore.collection('users').doc(uid).set(
            data,
            SetOptions(merge: true),
          );

      // Reload user data
      await _loadUserData(currentUser.value);
      return true;
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể cập nhật: $e',
          snackPosition: SnackPosition.TOP);
      return false;
    }
  }

  // Get avatar base64
  String? get avatarBase64 => userData.value?['avatarBase64'];
}
