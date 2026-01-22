/// Logger helper for debugging
class LoggerHelper {
  void success(String message, {String name = 'Success'}) {
    print('✅ [$name] $message');
  }

  void error(String message, {String name = 'Error'}) {
    print('❌ [$name] $message');
  }

  void logBlue(String message, {String name = 'Info'}) {
    print('🔵 [$name] $message');
  }

  void logWhite(String message, {String name = 'Log'}) {
    print('⚪ [$name] $message');
  }

  void warning(String message, {String name = 'Warning'}) {
    print('⚠️ [$name] $message');
  }
}

final loggerHelper = LoggerHelper();
