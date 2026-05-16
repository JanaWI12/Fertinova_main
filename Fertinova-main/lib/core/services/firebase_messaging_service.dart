import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FirebaseMessagingService {
  static final FirebaseMessagingService _instance =
      FirebaseMessagingService._internal();
  factory FirebaseMessagingService() => _instance;
  FirebaseMessagingService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> initialize() async {
    // Request permission for notifications (required for iOS)
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('✅ User granted permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      print('⚠️ User granted provisional permission');
    } else {
      print('❌ User declined or has not accepted permission');
    }

    // Get the device token
    print('🔄 Getting device token...');
    String? token = await _firebaseMessaging.getToken();
    if (token != null) {
      print('========================================');
      print('📱 FCM Device Token: $token');
      print('========================================');
      await _storeDeviceToken(token);
    } else {
      print('❌ Failed to get device token');
    }

    // Listen for token refresh
    _firebaseMessaging.onTokenRefresh.listen((newToken) {
      print('🔄 Token refreshed: $newToken');
      _storeDeviceToken(newToken);
    });

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📨 Received message in foreground: ${message.messageId}');
      // Handle foreground message if needed
    });

    // Handle background messages
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('📨 Message opened from background: ${message.messageId}');
      // Navigate to specific screen when notification is tapped
    });
  }

  Future<void> _storeDeviceToken(String token) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        print('❌ No user logged in');
        return;
      }

      // Check if token already exists for this user
      final existingToken = await _supabase
          .from('device_tokens')
          .select()
          .eq('user_id', user.id)
          .eq('device_token', token)
          .maybeSingle();

      if (existingToken == null) {
        // Insert new token
        await _supabase.from('device_tokens').insert({
          'user_id': user.id,
          'device_token': token,
          'platform': 'android', // Change to 'ios' for iOS
        });
        print('✅ Device token stored successfully');
      } else {
        // Update existing token
        await _supabase
            .from('device_tokens')
            .update({'is_active': true, 'updated_at': DateTime.now().toIso8601String()})
            .eq('user_id', user.id)
            .eq('device_token', token);
        print('✅ Device token updated successfully');
      }
    } catch (e) {
      print('❌ Error storing device token: $e');
    }
  }

  Future<void> removeDeviceToken() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      String? token = await _firebaseMessaging.getToken();
      if (token != null) {
        await _supabase
            .from('device_tokens')
            .update({'is_active': false})
            .eq('user_id', user.id)
            .eq('device_token', token);
        print('✅ Device token removed successfully');
      }
    } catch (e) {
      print('❌ Error removing device token: $e');
    }
  }
}
