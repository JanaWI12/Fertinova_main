import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  static const String baseUrl = 'https://nswanmpgssxxwmtghrws.supabase.co';
  static const String anonKey =
      'sb_publishable_FDZB6IwT10PNzGffQMBgSQ_KS-sTG33';

  // Python API URL - use environment variable or fallback to 192.168.100.69
  // For mobile, set PYTHON_API_URL in .env file to your device IP (e.g., http://192.168.100.69:8050)
  static String get pythonApiUrl {
    return dotenv.env['PYTHON_API_URL'] ?? 'http://192.168.100.69:8050';
  }

  // WebSocket URL for Python API
  static String get pythonWsUrl {
    String apiUrl = pythonApiUrl;
    return apiUrl.replaceFirst('http', 'ws') + '/ws';
  }
}

class AppStrings {
  static const String appName = 'Ferti Nova';
  static const String login = 'Login';
  static const String signup = 'Sign Up';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String name = 'Name';
  static const String role = 'Role';
  // Add more strings as needed
}

class AppRoutes {
  static const String roleSelector = '/role-selector';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String profile = '/profile';
  // Add more routes
}
