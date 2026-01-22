import 'package:get/get.dart';
import 'app_routes.dart';
import '../../modules/auth/auth_binding.dart';
import '../../modules/auth/login_page.dart';
import '../../modules/auth/register_page.dart';
import '../../modules/auth/forgot_password_page.dart';
import '../../modules/home/home_binding.dart';
import '../../modules/home/home_page.dart';
import '../../modules/deck/deck_binding.dart';
import '../../modules/deck/deck_page.dart';
import '../../modules/study/study_binding.dart';
import '../../modules/study/study_page.dart';
import '../../modules/quiz/quiz_binding.dart';
import '../../modules/quiz/quiz_page.dart';
import '../../modules/match/match_binding.dart';
import '../../modules/match/match_page.dart';
import '../../modules/test/test_binding.dart';
import '../../modules/test/test_page.dart';
import '../../modules/settings/settings_binding.dart';
import '../../modules/settings/settings_page.dart';
import '../../modules/exam/exam_binding.dart';
import '../../modules/exam/exam_list_page.dart';
import '../../modules/exam/create_exam_page.dart';
import '../../modules/exam/take_exam_page.dart';
import '../../modules/exam/exam_submissions_page.dart';
import '../../modules/classroom/classroom_binding.dart';
import '../../modules/classroom/classroom_list_page.dart';
import '../../modules/classroom/classroom_detail_page.dart';
import '../../modules/profile/profile_page.dart';

/// App pages configuration
abstract class AppPages {
  static final pages = <GetPage>[
    // Auth pages
    GetPage(
      name: Routes.LOGIN,
      page: () => const LoginPage(),
      binding: AuthBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.REGISTER,
      page: () => const RegisterPage(),
      binding: AuthBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FORGOT_PASSWORD,
      page: () => const ForgotPasswordPage(),
      binding: AuthBinding(),
      transition: Transition.rightToLeft,
    ),

    // Main pages
    GetPage(
      name: Routes.HOME,
      page: () => const HomePage(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
    ),

    // Deck pages
    GetPage(
      name: Routes.DECK_DETAIL,
      page: () => const DeckPage(),
      binding: DeckBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.STUDY,
      page: () => const StudyPage(),
      binding: StudyBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.QUIZ,
      page: () => const QuizPage(),
      binding: QuizBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.MATCH,
      page: () => const MatchPage(),
      binding: MatchBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.TEST,
      page: () => const TestPage(),
      binding: TestBinding(),
      transition: Transition.fadeIn,
    ),

    // Settings
    GetPage(
      name: Routes.SETTINGS,
      page: () => const SettingsPage(),
      binding: SettingsBinding(),
      transition: Transition.rightToLeft,
    ),

    // Exam routes
    GetPage(
      name: Routes.EXAM_LIST,
      page: () => const ExamListPage(),
      binding: ExamBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.CREATE_EXAM,
      page: () => const CreateExamPage(),
      binding: ExamBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.TAKE_EXAM,
      page: () => const TakeExamPage(),
      binding: ExamBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.SUBMISSION,
      page: () => const ExamSubmissionsPage(),
      binding: ExamBinding(),
      transition: Transition.rightToLeft,
    ),

    // Classroom routes
    GetPage(
      name: Routes.CLASSROOM_LIST,
      page: () => const ClassroomListPage(),
      binding: ClassroomBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.CLASSROOM_DETAIL,
      page: () => const ClassroomDetailPage(),
      binding: ClassroomBinding(),
      transition: Transition.rightToLeft,
    ),

    // Profile route
    GetPage(
      name: Routes.PROFILE,
      page: () => const ProfilePage(),
      transition: Transition.rightToLeft,
    ),
  ];
}
