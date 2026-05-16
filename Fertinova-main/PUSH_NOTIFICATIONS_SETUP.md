# إعداد Push Notifications باستخدام Supabase + FCM

## الخطوات المنفذة ✅

1. **إضافة firebase_messaging إلى pubspec.yaml** - تم
2. **إنشاء جدول device_tokens في Supabase** - تم (ملف SQL)
3. **إنشاء خدمة FirebaseMessagingService في Flutter** - تم
4. **إنشاء Supabase Edge Function** - تم
5. **تحديث main.dart لتهيئة الخدمة** - تم

## الخطوات المتبقية 📋

### 1. تثبيت الحزم
```bash
flutter pub get
```

### 2. إعداد Firebase Console

1. اذهب إلى [Firebase Console](https://console.firebase.google.com/)
2. أنشئ مشروع جديد أو استخدم مشروع موجود
3. أضف تطبيق Android:
   - اسم الحزمة: `com.example.fertinova` (أو اسم الحزمة الخاص بك)
   - حمل ملف `google-services.json` وضعه في `android/app/`
4. من Project Settings > Cloud Messaging:
   - انسخ **Server Key** وضعه في Edge Function
   - انسخ **Sender ID** (اختياري)

### 3. إعداد google-services.json

أضف إلى `android/app/build.gradle`:
```gradle
apply plugin: 'com.google.gms.google-services'
```

أضف إلى `android/build.gradle`:
```gradle
dependencies {
    classpath 'com.google.gms:google-services:4.3.15'
}
```

### 4. تشغيل SQL في Supabase

1. اذهب إلى Supabase Dashboard
2. افتح SQL Editor
3. شغل الملف `supabase_device_tokens_setup.sql`
4. سيتم إنشاء جدول `device_tokens`

### 5. نشر Edge Function

1. استبدل `YOUR_FCM_SERVER_KEY_HERE` في `supabase/edge-functions/send-push-notification/index.ts` بـ FCM Server Key الخاص بك
2. نشر Edge Function:
```bash
supabase functions deploy send-push-notification
```

### 6. تفعيل Realtime في Supabase Dashboard

1. اذهب إلى Supabase Dashboard
2. Database > Replication
3. اختر الجدول المطلوب (مثلاً `stream_analysis`)
4. فعّل Realtime للجدول
5. أضف Trigger للجدول لاستدعاء Edge Function

### 7. إعداد Webhook Trigger

في Supabase SQL Editor، شغل:
```sql
-- إنشاء Webhook Trigger
CREATE OR REPLACE FUNCTION handle_stream_changes()
RETURNS TRIGGER AS $$
BEGIN
  -- استدعاء Edge Function
  PERFORM net.http_post(
    url := 'https://your-project.supabase.co/functions/v1/send-push-notification',
    headers := jsonb_build_object('Authorization', 'Bearer YOUR_ANON_KEY'),
    body := jsonb_build_object('record', NEW, 'type', TG_OP)
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- إنشاء Trigger على جدول stream_analysis
CREATE TRIGGER on_stream_change
AFTER INSERT OR UPDATE ON stream_analysis
FOR EACH ROW
EXECUTE FUNCTION handle_stream_changes();
```

## اختبار الإشعارات 🧪

1. شغل التطبيق على جهاز Android
2. سجل الدخول للتأكد من تخزين device_token
3. تحقق من جدول `device_tokens` في Supabase
4. أضف سجل جديد في جدول `stream_analysis`
5. ستصلك إشعار على الهاتف

## ملاحظات مهمة ⚠️

- تأكد من منح إذن الإشعارات في التطبيق
- FCM Server Key يجب أن يكون آمناً ولا يتم مشاركته
- Edge Function تحتاج إلى إعدادات البيئة (Environment Variables)
- تأكد من أن Edge Function لديها صلاحية الوصول لجدول device_tokens

## حل المشاكل 🔧

**المشكلة**: أخطاء في firebase_messaging
**الحل**: شغل `flutter pub get` لإثبات الحزم

**المشكلة**: الإشعارات لا تصل
**الحل**: تحقق من:
- FCM Server Key صحيح
- device_token مخزن في Supabase
- Edge Function منشورة وتعمل
- Realtime مفعل للجدول
