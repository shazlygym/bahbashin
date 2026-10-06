# بهبشين (Bahbashin)

تطبيق خدمات مجتمعية لقرية بهبشين — Flutter (موبايل) + Laravel 11 (API) + MySQL.

## بنية المشروع

```
bahbashin/
├── backend/     → مشروع Laravel 11 (API + لوحة تحكم أدمن)
├── mobile/      → مشروع Flutter (iOS + Android)
└── API.md       → توثيق كامل للـ API
```

## الخدمات (12 موديول)

محفظي القرآن، الأطباء، مكتبة خدمية، إعلانات، حرفيين (سباكين وكهربائيين)، سواقين، الخدمات والمحلات، المفقودات، وفيات، مواصلات، أخبار، دليفري (وصلي لحد البيت) — إضافة للبحث الشامل والإشعارات والإبلاغ عن المحتوى.

---

## تشغيل الـ Backend

المتطلبات: PHP 8.2+ مع الإضافات القياسية، Composer، MySQL (أو SQLite للتجربة).

```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate

# جهز قاعدة بيانات MySQL باسم bahbashin (أو استخدم SQLite كما في .env.example)
php artisan migrate --seed

# رابط الصور
php artisan storage:link

php artisan serve
```

السيرفر يشتغل على `http://localhost:8000` والـ API على `/api/...`.

### بيانات تجريبية

`php artisan db:seed --class=DemoSeeder` يضيف بيانات تجريبية لكل الخدمات (أطباء، حرفيين، إعلانات، أخبار...).

### حساب الأدمن

- الرقم الافتراضي: `01000000000` (يُعدل من `ADMIN_DEFAULT_PHONE` في .env ثم إعادة seed).
- الدخول للوحة: `http://localhost:8000/admin` — بنفس نظام OTP.
- في وضع التطوير (`OTP_DEBUG=true`) كود التحقق يظهر في صفحة الدخول وفي استجابة الـ API بدل إرسال SMS حقيقي.

### ربط SMS حقيقي

افتراضيًا الأكواد بتتكتب في اللوج (`LogSmsSender`). لتشغيل SMS حقيقي أنشئ class يطبق
`App\Services\SmsSender` (مثلًا عبر مزود SMS مصري) وربطه في `AppServiceProvider::register`.

### ملاحظة أمان

تم تعطيل `policy.advisories.block` محليًا في Composer لتثبيت Laravel 11 (بعض الإصدارات فيها
تنبيهات أمان معروفة تتعلق أساسًا بصفحة الخطأ في وضع `APP_DEBUG=true`). **عند النشر الفعلي
اتأكد من `APP_DEBUG=false` وحدّث إصدار الـ framework لأحدث نسخة متاحة.**

---

## تشغيل الـ Mobile (Flutter)

المتطلبات: Flutter SDK 3.22+.

```bash
cd mobile
flutter create . --platforms=android,ios --org com.bahbashin   # يولد مجلدات android/ios
flutter pub get
flutter run
```

> أول `flutter create .` بيسيب ملفات الكود الحالية زي ما هي ويضيف هيكل المنصات فقط.

### تغيير عنوان الـ API

عدّل `baseUrl` في `lib/core/constants/app_constants.dart`:

- محاكي Android: `http://10.0.2.2:8000/api`
- محاكي iOS: `http://127.0.0.1:8000/api`
- جهاز حقيقي: IP الجهاز اللي عليه السيرفر في نفس الشبكة.

### صلاحية الإنترنت (Android)

بعد أول `flutter create .`، اتأكد إن `android/app/src/main/AndroidManifest.xml` فيه:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

(القوالب الافتراضية بتضيفها للـ debug فقط).

### الخطوط

التطبيق يستخدم خط **Tajawal** (ملفاته داخل `assets/fonts/`). لتحويله إلى Cairo:
حمّل ملفات Cairo الثابتة وضعها بنفس المسار وغيّر اسم الـ family في `pubspec.yaml` و`app_theme.dart`.

---

## البنية التقنية

### Backend

- **Laravel 11 + Sanctum**: توكنات Bearer لكل مستخدم.
- **تسجيل دخول برقم الهاتف + OTP** (كود 6 أرقام، صلاحية 10 دقائق، حماية من التكرار).
- **Repository pattern**: `app/Repositories` (BaseRepository + مستودع لكل موديول) — كاش بسيط بنظام version keys للأخبار والإعلانات.
- **Services**: `OtpService`, `MediaService`, `SmsSender` (قابل للاستبدال).
- **Policies**: مالك المحتوى يعدل/يحذف محتواه، والأدمن يفعل كل شيء.
- **لوحة تحكم أدمن** ب Blade (RTL) مبنية على `config/admin.php` — إدارة كل الموديولز + المستخدمين + الإبلاغات + تغيير حالة طلبات الدليفري مع إشعار.
- **صور**: `attachments` polymorphic للمحتوى متعدد الصور + رفع للـ public disk.
- **إشعارات**: database notifications (ترحيب + تغيير حالة طلب الدليفري).

### Mobile

- **Flutter + Provider**: حالة التطبيق (مستخدم/توكن/الثيم).
- **RTL كامل + خط Tajawal** + دعم Dark mode من البداية (فكرة: `#FAFAF7` نهاري و `#131714` ليلي).
- **الهوية**: أخضر زيتوني `#2D5F3F` + ذهبي `#D4A93D` + تركواز `#3DBFB0` — بدون أي emoji، أيقونات Material فقط.
- **Bottom navigation** بمؤشر علوي للعنصر النشط: الرئيسية، الخدمات، الأخبار، حسابي.
- **قوائم لانهائية (infinite scroll)** موحدة عبر `PagedListView` مع Pagination من السيرفر.
- كل خدمة في `lib/features/<module>/` (model + repository + شاشات list/detail/form).

---

## اختبار سريع للـ API

```bash
# طلب كود
curl -X POST http://localhost:8000/api/auth/otp/request \
  -H "Accept: application/json" -H "Content-Type: application/json" \
  -d '{"phone":"01012345678"}'

# التحقق والتسجيل
curl -X POST http://localhost:8000/api/auth/otp/verify \
  -H "Accept: application/json" -H "Content-Type: application/json" \
  -d '{"phone":"01012345678","code":"123456","name":"اسمك"}'
```

التوثيق الكامل لكل endpoint: **[API.md](API.md)**
