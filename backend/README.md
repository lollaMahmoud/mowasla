# Mowasla Backend

Back end جاهز للتسليم بـ `PHP native + MySQL` ومناسب للشيرد هوست مباشرة.

## البنية

- `backend/public`
  هذا هو المجلد الذي يتم رفعه داخل `public_html/api` أو أي مسار ويب مخصص للـ API.
- `backend/src`
  يحتوي كود PHP native والإعدادات.
- `backend/database.sql`
  نسخة SQL للجداول لو أردت استيرادها يدويًا من phpMyAdmin.

## إعداد الشيرد هوست

1. أنشئ قاعدة بيانات MySQL من لوحة التحكم.
2. انسخ الملف `backend/src/config.example.php` إلى `backend/src/config.php`.
3. املأ بيانات الاستضافة داخل `config.php`.
4. ارفع محتوى `backend/public` إلى مجلد مثل `public_html/api`.
5. ارفع مجلد `backend/src` خارج `public_html` إن أمكن.
   إذا كانت الاستضافة لا تسمح بذلك، ارفعه داخل المشروع لكن لا تجعله متاحًا مباشرة للويب.
6. تأكد أن `mod_rewrite` يعمل لأن المشروع يستخدم `.htaccess`.

## قاعدة البيانات

- النظام يستطيع إنشاء الجداول تلقائيًا عند أول اتصال ناجح.
- ويمكنك بدلًا من ذلك استيراد ملف `backend/database.sql` يدويًا.
- الـ seed data يتم إضافتها تلقائيًا إذا كانت الجداول فارغة.

## مسار الـ API

مثال إنتاج:

```text
https://your-domain.com/api
```

## ملاحظات مهمة للتسليم

- الباك إند كله `PHP native` بدون أي framework.
- تم استبدال `SQLite` بالكامل بـ `MySQL/MariaDB`.
- مناسب للشيرد هوست ولا يحتاج سيرفر خاص.
- Driver OTP في نسخة التسليم الحالية ثابت `1234` ويجب تغييره قبل الإنتاج الحقيقي إذا أردت أمانًا أعلى.
