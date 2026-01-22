/// App-wide constants
class AppConstants {
  // Notification channel
  static const String notificationChannelId = 'normal_notifications';
  static const String notificationChannelName = 'Normal Notifications';
  static const String notificationChannelDescription =
      'This channel is used for normal notifications.';

  // Storage keys
  static const String fcmTokenKey = 'fcm_token';
  static const String userIdKey = 'user_id';
  static const String isNotificationEnabledKey = 'is_notification_enabled';

  // Firebase collections
  static const String usersCollection = 'users';
  static const String notificationsCollection = 'notifications';
  static const String settingsCollection = 'settings';

  // Notification settings
  static const int notificationTimeout = 30; // seconds
  static const int maxNotificationHistory = 100;

  // API endpoints (if using REST API for notifications)
  static const String notificationBaseUrl = 'https://your-api.com/api';
  static const String fcmTokenEndpoint = '/notifications/register-token';
  static const String sendNotificationEndpoint = '/notifications/send';
}
