/// Utility class for notification types
class NotiTypeUtils {
  // Quiz related notifications
  static const String quizCreated = 'quiz_created';
  static const String quizStarted = 'quiz_started';
  static const String quizEnded = 'quiz_ended';
  static const String quizScoreReady = 'quiz_score_ready';

  // Classroom related notifications
  static const String classroomInvite = 'classroom_invite';
  static const String classroomAnnouncement = 'classroom_announcement';
  static const String classroomMemberJoined = 'classroom_member_joined';

  // Deck related notifications
  static const String deckShared = 'deck_shared';
  static const String deckCommented = 'deck_commented';
  static const String deckLiked = 'deck_liked';

  // Exam related notifications
  static const String examScheduled = 'exam_scheduled';
  static const String examStarted = 'exam_started';
  static const String examResultReady = 'exam_result_ready';

  // Study related notifications
  static const String studyReminder = 'study_reminder';
  static const String studyMilestone = 'study_milestone';

  // Match related notifications
  static const String matchInvite = 'match_invite';
  static const String matchStarted = 'match_started';
  static const String matchEnded = 'match_ended';

  // System notifications
  static const String systemUpdate = 'system_update';
  static const String maintenanceAlert = 'maintenance_alert';
  static const String error = 'error';

  // Related type (legacy)
  static const String relatedType = 'related_type';
  static const String supplierRegistrationApproved =
      'supplier_registration_approved';
  static const String supplierRegistrationRejected =
      'supplier_registration_rejected';
  static const String shipmentStatusChange = 'shipment_status_change';
  static const String newOrderForSupplier = 'new_order_for_supplier';
  static const String quoteRequestForSupplier = 'quote_request_for_supplier';
  static const String quoteSelectedByAdmin = 'quote_selected_by_admin';
  static const String quoteRejectedByAdmin = 'quote_rejected_by_admin';
  static const String newQuoteForCustomer = 'new_quote_for_customer';

  /// Get human-readable title for notification type
  static String getTitle(String type) {
    switch (type) {
      case quizCreated:
        return 'Quiz Created';
      case quizStarted:
        return 'Quiz Started';
      case quizEnded:
        return 'Quiz Ended';
      case quizScoreReady:
        return 'Your Score is Ready';
      case classroomInvite:
        return 'Classroom Invitation';
      case classroomAnnouncement:
        return 'New Announcement';
      case classroomMemberJoined:
        return 'New Member Joined';
      case deckShared:
        return 'Deck Shared With You';
      case deckCommented:
        return 'New Comment on Deck';
      case deckLiked:
        return 'Someone Liked Your Deck';
      case examScheduled:
        return 'Exam Scheduled';
      case examStarted:
        return 'Exam Started';
      case examResultReady:
        return 'Exam Results Available';
      case studyReminder:
        return 'Study Reminder';
      case studyMilestone:
        return 'Study Milestone Reached';
      case matchInvite:
        return 'Match Invitation';
      case matchStarted:
        return 'Match Started';
      case matchEnded:
        return 'Match Ended';
      case systemUpdate:
        return 'System Update';
      case maintenanceAlert:
        return 'Maintenance Alert';
      default:
        return 'Notification';
    }
  }

  /// Get icon for notification type
  static String getIcon(String type) {
    switch (type) {
      case quizCreated:
      case quizStarted:
      case quizEnded:
        return '📝';
      case quizScoreReady:
        return '⭐';
      case classroomInvite:
      case classroomAnnouncement:
      case classroomMemberJoined:
        return '📚';
      case deckShared:
      case deckCommented:
      case deckLiked:
        return '♥️';
      case examScheduled:
      case examStarted:
      case examResultReady:
        return '🎯';
      case studyReminder:
        return '⏰';
      case studyMilestone:
        return '🏆';
      case matchInvite:
      case matchStarted:
      case matchEnded:
        return '🎮';
      case systemUpdate:
        return '🔄';
      case maintenanceAlert:
        return '⚠️';
      default:
        return '🔔';
    }
  }
}
