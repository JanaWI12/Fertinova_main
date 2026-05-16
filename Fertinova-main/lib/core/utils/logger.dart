class Logger {
  static void log(String message) {
    // Simple logger, can be replaced with a proper logging package
    print('[LOG] $message');
  }

  static void error(String message) {
    print('[ERROR] $message');
  }
}
