# بهبشين — توثيق الـ API

وثيقة كل الـ endpoints الخاصة بتطبيق **بهبشين** (خدمات مجتمعية لقرية بهبشين).

- **Base URL**: `http://<server>:8000/api`
- **المصادقة**: Laravel Sanctum (Bearer Token) — هيدر `Authorization: Bearer <token>`
- **كل الطلبات** المفروض تبعت معاها `Accept: application/json`
- **اللغة**: عربي — كل الرسائل والمحتوى عربي

---

## القواعد العامة

### شكل الاستجابة

**قائمة مقسمة صفحات (Paginated list):**

```json
{
  "data": [ { ... } ],
  "links": { "first": "...", "last": "...", "prev": null, "next": "..." },
  "meta": { "current_page": 1, "last_page": 3, "per_page": 15, "total": 40 }
}
```

**عنصر واحد (Single resource):** بيانات العنصر مباشرة داخل `data`.

**خطأ التحقق (422):**

```json
{ "message": "The given data was invalid.", "errors": { "phone": ["..."] } }
```

**أخطاء عامة:** `{ "message": "..." }` مع كود 401 (غير مسجل)، 403 (ممنوع)، 404 (مش موجود).

### Pagination

كل القوائم بتقبل: `?page=1&per_page=15` (الحد الأقصى لـ per_page هو 50).

### رفع الصور

- الصور المتعددة (إعلانات، مفقودات): تبعت `images[]` كملفات multipart مع طلب الإنشاء/التعديل.
- الصورة المنفردة (مكتبة، أخبار، الحرفيين): حقل `image`.
- حذف صورة من المحتوى: ابعت `remove_attachment_ids[]` مع طلب التعديل.
- رفع منفرد: `POST /uploads` (مفيد لصورة البروفايل).

### القيم المحفوظة (Enums)

| الحقل | القيم |
|---|---|
| `role` | `user` , `admin` |
| `quran_teachers.gender` | `male` , `female` |
| `quran_teachers.type` | `teacher` (معلم تحفيظ) , `hafiz` (حافظ) |
| `library_items.kind` | `book` , `memo` , `other` |
| `library_items.availability` | `borrow` , `sale` , `both` |
| `library_items.status` | `available` , `unavailable` |
| `lost_items.type` | `lost` , `found` |
| `lost_items.kind` | `item` , `animal` |
| `lost_items.status` | `open` , `closed` |
| `delivery_orders.status` | `pending` , `accepted` , `on_the_way` , `delivered` , `cancelled` |
| `categories.type` | `shop` , `ad` , `library` , `lost` |

---

## 1) المصادقة والبروفايل

| Method | Endpoint | الحماية | الوصف |
|---|---|---|---|
| POST | `/auth/otp/request` | عام | طلب كود تحقق لرقم الهاتف |
| POST | `/auth/otp/verify` | عام | التحقق + دخول أو تسجيل جديد |
| GET | `/auth/me` | مسجل | بيانات المستخدم الحالي |
| POST | `/auth/logout` | مسجل | حذف التوكن الحالي |
| POST | `/auth/profile` | مسجل | تعديل الاسم / صورة البروفايل |
| GET | `/auth/me/posts?type=...` | مسجل | منشوراتي (ads / lost-items / deaths / library-items / delivery-orders) |

### POST `/auth/otp/request`

```json
{ "phone": "01012345678" }
```

الاستجابة:

```json
{ "message": "تم إرسال كود التحقق برسالة نصية.", "debug_code": "123456" }
```

> `debug_code` يظهر فقط في وضع التطوير (`OTP_DEBUG=true` في .env) بدل إرسال SMS حقيقي.

### POST `/auth/otp/verify`

```json
{ "phone": "01012345678", "code": "123456", "name": "اسم المستخدم" }
```

- لو الرقم **موجود**: يدخل مباشرة ويبعت التوكن (الاسم يتجاهل).
- لو الرقم **جديد** ومفيش `name`: يرجع 422 مع خطأ في `name` → التطبيق يطلب الاسم ويعيد الإرسال.

الاستجابة:

```json
{
  "token": "1|xxxx...",
  "is_new_user": true,
  "user": { "id": 5, "name": "...", "phone": "...", "avatar": null, "role": "user" }
}
```

### POST `/auth/profile`

multipart: `name` (اختياري) + `avatar` (صورة اختيارية). ترجع بيانات المستخدم المحدثة.

---

## 2) الشاشة الرئيسية والبحث

### GET `/home` (عام)

يرجع آخر المحتوى للشاشة الرئيسية:

```json
{ "news": [...5 أخيرة], "deaths": [...4], "ads": [...6], "lost_items": [...4] }
```

### GET `/search?q=كلمة` (عام)

بحث شامل، يرجع مجموعات بكل خدمة (4 نتائج لكل مجموعة كحد أقصى):

```json
{
  "quran_teachers": [], "doctors": [], "craftsmen": [], "drivers": [],
  "shops": [], "transports": [], "news": [], "ads": []
}
```

### GET `/categories?type=shop` (عام)

تصنيفات: `shop` للمحلات، `ad` للإعلانات، `library` للمكتبة، `lost` للمفقودات.

---

## 3) محفظي القرآن (`/quran-teachers`) — قراءة فقط

يُدار من لوحة الأدمن. فلاتر: `?gender=male|female&type=teacher|hafiz&q=...`

**GET `/quran-teachers`** و **GET `/quran-teachers/{id}`**

```json
{ "id": 1, "name": "الشيخ محمود", "phone": "010...", "gender": "male", "type": "teacher", "place": "مسجد القرية", "notes": "..." }
```

---

## 4) الأطباء (`/doctors`) — قراءة فقط

فلاتر: `?specialty=...&q=...`

```json
{ "id": 1, "name": "د. كريم", "specialty": "باطنة", "clinic_name": "...", "address": "...", "phone": "...", "appointment_note": "السبت-الأربعاء 6م-10م" }
```

---

## 5) المكتبة الخدمية (`/library-items`)

فلاتر: `?kind=book|memo|other&stage=أولى ثانوي&availability=borrow|sale|both&q=...`

- **GET /library-items** , **GET /library-items/{id}** — عام.
- **POST /library-items** (مسجل): `title`*, `author`, `kind`*, `stage`, `subject`, `availability`*, `price`, `phone`, `notes`, `image` (ملف).
- **POST /library-items/{id}** (المالك أو الأدمن): نفس الحقول + `status=available|unavailable`.
- **DELETE /library-items/{id}** (المالك أو الأدمن).

```json
{ "id": 1, "title": "مذكرة رياضيات", "author": null, "kind": "memo", "stage": "أولى ثانوي", "subject": "رياضيات", "availability": "borrow", "price": null, "phone": "...", "image": null, "status": "available", "notes": null, "is_owner": true }
```

---

## 6) الإعلانات (`/ads`)

فلاتر: `?category_id=1&q=...` (الإعلانات المميزة تظهر أولًا).

- **GET /ads** , **GET /ads/{id}** — عام.
- **POST /ads** (مسجل، multipart): `title`*, `body`*, `price`, `phone`, `place`, `category_id`, `images[]` (حتى 6 صور، 4MB لكل صورة).
- **POST /ads/{id}** (المالك أو الأدمن): نفس الحقول + `remove_attachment_ids[]`.
- **DELETE /ads/{id}** (المالك أو الأدمن).

```json
{
  "id": 1, "title": "تلاجة للبيع", "body": "...", "price": 3500, "phone": "...", "place": "...",
  "is_featured": false,
  "category": { "id": 2, "type": "ad", "name": "بيع" },
  "images": [ { "id": 5, "url": "http://.../storage/uploads/ads/2026/09/xxx.jpg" } ],
  "user": { "id": 2, "name": "محمد" },
  "is_owner": true,
  "created_at": "2026-09-25T18:00:00.000000Z"
}
```

---

## 7) الحرفيين (`/craftsmen`)

فلاتر: `?craft=سباك&sort=rating&q=...` (`sort=rating` يرتب بالأعلى تقييمًا).

- **GET /craftsmen** , **GET /craftsmen/{id}** — عام. التفاصيل تشمل `ratings` (آخر 20) و `my_rating` لو مسجل.
- **POST /craftsmen/{id}/ratings** (مسجل): `stars`* (1-5) + `comment` — تقييم واحد لكل مستخدم، الإعادة تحدثه.

```json
{ "id": 1, "name": "عم صابر", "craft": "سباك", "phone": "...", "description": "...", "address": "...", "image": "...", "rating_avg": 5.0, "ratings_count": 3 }
```

---

## 8) السواقين (`/drivers`) — قراءة فقط

فلاتر: `?vehicle_type=توك توك&q=...`

```json
{ "id": 1, "name": "عم عبد الحميد", "vehicle_type": "توك توك", "phone": "...", "areas": "داخل القرية", "description": "...", "price_note": "حسب المكان" }
```

---

## 9) الخدمات والمحلات (`/shops`) — قراءة فقط

فلاتر: `?category_id=1&q=...`

```json
{ "id": 1, "name": "بقالة السلام", "category": { "id": 1, "name": "بقالة" }, "owner_name": "عم رجب", "phone": "...", "address": "...", "description": "...", "image": null }
```

> نفس جدول المحلات ده بيتستخدم كقائمة المحلات في الدليفري (`shop_id`).

---

## 10) المفقودات (`/lost-items`)

فلاتر: `?type=lost|found&kind=item|animal&status=open|closed&q=...`

- **GET /lost-items** , **GET /lost-items/{id}** — عام.
- **POST /lost-items** (مسجل، multipart): `type`*, `kind`*, `title`*, `description`*, `place`, `lost_date` (Y-m-d), `phone`, `images[]`.
- **POST /lost-items/{id}** (المالك أو الأدمن): نفس الحقول + `remove_attachment_ids[]`.
- **POST /lost-items/{id}/close** (المالك أو الأدمن) — غلق الإعلان.
- **DELETE /lost-items/{id}** (المالك أو الأدمن).

---

## 11) الوفيات (`/deaths`)

- **GET /deaths** , **GET /deaths/{id}** — عام (مرتبة بتاريخ الوفاة).
- **POST /deaths** (مسجل): `deceased_name`*, `age`, `death_date`, `funeral_time`, `funeral_mosque`, `burial_place`, `condolence_place`, `condolence_from`, `condolence_to`, `family_note`, `notes`.
- **POST /deaths/{id}** (المالك أو الأدمن) , **DELETE /deaths/{id}**.

```json
{
  "id": 1, "deceased_name": "المرحوم الحاج إبراهيم", "age": 78,
  "death_date": "2026-09-23", "funeral_time": "بعد العصر", "funeral_mosque": "المسجد الكبير",
  "burial_place": "مقبرة القرية", "condolence_place": "منزل أولاد المرحوم",
  "condolence_from": "2026-09-24", "condolence_to": "2026-09-27",
  "family_note": "..." , "is_owner": false
}
```

---

## 12) المواصلات (`/transports`) — قراءة فقط

فلاتر: `?from=بهبشين&to=بنها&q=...` (بحث في الاتجاهين).

```json
{ "id": 1, "line_name": "بهبشين - بنها", "from_place": "بهبشين", "to_place": "بنها", "times": "6ص - 12م - 6م", "days": "يومياً", "price": 15, "phone": "...", "notes": null }
```

---

## 13) الأخبار (`/news`)

- **GET /news** , **GET /news/{id}** — عام (المثبت أولًا؛ العرض يزيد عدّاد المشاهدات).
- **POST /news** (أدمن فقط، multipart): `title`*, `body`*, `image`, `is_pinned`, `published_at`.
- **POST /news/{id}** , **DELETE /news/{id}** (أدمن فقط).

---

## 14) الدليفري — وصلي لحد البيت (`/delivery-orders`)

- **GET /delivery-orders** (مسجل) — طلباتي أنا. فلتر `?status=...`
- **POST /delivery-orders** (مسجل): `items`*, `address`*, `phone`*, `shop_id` (من /shops) أو `shop_name` نصًا، `notes`.
- **GET /delivery-orders/{id}** (المالك أو الأدمن).
- **POST /delivery-orders/{id}/cancel** (المالك أو الأدمن — ما دامت `pending`/`accepted`).

تغيير حالة الطلب بيتم من لوحة الأدمن، وبيرسل إشعار لصاحب الطلب.

---

## 15) الإبلاغات والإشعارات والرفع

### POST `/reports` (مسجل)

```json
{ "reportable_type": "ad", "reportable_id": 3, "reason": "محتوى غير لائق", "note": "..." }
```

`reportable_type` المسموح: `ad`, `lost_item`, `death`, `news`, `craftsman`, `driver`, `shop`, `transport`, `library_item`, `quran_teacher`.

### GET `/notifications` (مسجل)

إشعارات المستخدم (paginated). **POST `/notifications/{id}/read`** , **POST `/notifications/read-all`**.

```json
{ "id": "uuid", "type": "App\\Notifications\\DeliveryOrderStatusChanged", "title": "تحديث طلب التوصيل", "body": "طلبك رقم #2 بقيت حالته: في الطريق إليك", "read_at": null, "created_at": "..." }
```

### POST `/uploads` (مسجل، multipart)

`image`* + `folder` اختياري (`misc|library|news|ads|lost-items`)

```json
{ "path": "uploads/misc/2026/09/xxx.jpg", "url": "http://.../storage/uploads/misc/2026/09/xxx.jpg" }
```

---

## 16) لوحة تحكم الأدمن (ويب — مش API)

على العنوان: `http://<server>:8000/admin`

- الدخول برقم هاتف الأدمن + كود OTP (نفس نظام التطبيق؛ الكود يظهر في صفحة الدخول في وضع التطوير).
- إدارة كل الموديولز (إضافة/تعديل/حذف/بحث) + المستخدمين (إيقاف/ترقية) + الإبلاغات (حذف المحتوى المخالف) + طلبات الدليفري (تغيير الحالة مع إشعار تلقائي).
