# قواعد بناء شاشات الموديولز في تطبيق بهبشين

الملف ده مرجع موحد لأي حد (أو agent) بيضيف موديول جديد للتطبيق.

## هيكل الموديول

```
lib/features/<module>/
├── data/
│   ├── <model>_model.dart        # موديل البيانات (موجود مسبقًا)
│   └── <module>_repository.dart  # مستودع الـ API (موجود مسبقًا)
└── screens/
    ├── <module>s_list_screen.dart    # قائمة
    ├── <module>_detail_screen.dart   # تفاصيل
    └── <module>_form_screen.dart     # إضافة/تعديل (لو المستخدم يضيف)
```

## المكونات الجاهزة (استخدمها دايمًا - متكتبش بدائل)

| المكون | المسار | الاستخدام |
|---|---|---|
| `ApiClient.I` | `core/api/api_client.dart` | `.get()` `.post()` `.postForm()` `.delete()` `.getPaged(path, query, page)` |
| `PagedListView<T>` | `core/widgets/paged_list_view.dart` | أي قائمة صفحات (بيدير التحميل والفراغ والخطأ تلقائيًا) |
| `AppCard` | `core/widgets/app_card.dart` | البطاقات |
| `AppButton` | `core/widgets/app_button.dart` | الأزرار (فيه loading) |
| `AppTextField` | `core/widgets/app_text_field.dart` | حقول الإدخال |
| `NetImage` | `core/widgets/net_image.dart` | صور الشبكة |
| `EmptyState` / `ErrorRetry` | `core/widgets/states.dart` | حالات الفراغ والخطأ |
| `ContactButtons` | `core/widgets/contact_buttons.dart` | أزرار اتصال + واتساب |
| `InfoRow` | `core/widgets/contact_buttons.dart` | صف معلومة في التفاصيل |
| `StatusChip` | `core/widgets/status_chip.dart` | شرائط الحالات الملونة |
| `RatingStars` | `core/widgets/rating_stars.dart` | النجوم (عرض/إدخال) |
| `showReportSheet` | `core/widgets/actions.dart` | الإبلاغ عن محتوى |
| `confirmDialog` / `showAppSnack` | `core/widgets/actions.dart` | تأكيد + رسائل |
| `SectionTitle` | `core/widgets/section_title.dart` | عنوان قسم |
| `AppState.I` | `core/providers/app_state.dart` | `isLoggedIn`, `isAdmin`, `user` |
| `Routes.phoneLogin` | `core/router.dart` | مسار تسجيل الدخول |
| `Formatters` | `core/utils/formatters.dart` | تواريخ وأرقام |
| `Validators` | `core/utils/validators.dart` | التحقق من الحقول |
| `AppColors` | `core/theme/app_colors.dart` | ألوان الهوية |

## قاعدة الألوان

- مفيش ألوان hard-coded خارج `AppColors` (عدا الأبيض/الشفاف في الأماكن فوق الخلفيات).
- ممنوع تمامًا أي emoji — أيقونات `Icons.*` فقط.
- الخط Tajawal بيتطبق تلقائيًا من الثيم، متحددش fontFamily يدوي إلا في العناصر فوق الخلفيات الملونة.

## نمط شاشة القائمة (اتبع ads_list_screen.dart)

```dart
class XListScreen extends StatefulWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('...')),
      floatingActionButton: AppState.I.isLoggedIn ? FloatingActionButton.extended(...) : null,
      body: Column(children: [
        // فلاتر ChoiceChip اختيارية
        Expanded(
          child: PagedListView<Model>(
            key: ValueKey('...'), // يتغير مع تغيير الفلاتر لإعادة التحميل
            emptyMessage: '...',
            emptyIcon: Icons....,
            fetch: (int page) => ApiClient.I.getPaged('/endpoint',
                query: <String, dynamic>{...الفلاتر}, page: page),
            fromJson: Model.fromJson,
            itemBuilder: (context, item) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _card(context, item),
            ),
          ),
        ),
      ]),
    );
  }
}
```

## نمط شاشة التفاصيل (اتبع ad_detail_screen.dart / craftsman_detail_screen.dart)

- StatefulWidget فيه: `_loading`, `_item`, `_error`, `_load()` بتجيب بالـ id من الـ repository.
- `_loading` → CircularProgressIndicator، `_error` → `ErrorRetry(onRetry: _load)`.
- التفاصيل بترجع من الـ repository: `repo.getById(id)` والاستجابة جواها `data`.
- أزرار التواصل عبر `ContactButtons(phone: ...)`.
- زر إبلاغ: `showReportSheet(context, type: '<reportable_type>', id: item.id)`.
- لو المستخدم مالك المحتوى (`isOwner`): أزرار تعديل (يفتح النموذج بالـ id كـ arguments) وحذف (بـ confirmDialog).

## نمط نموذج الإضافة/التعديل (اتبع ad_form_screen.dart)

- `widget.editId == null` → إضافة، غير كده تعديل (يحمّل البيانات ويعبي الحقول).
- `Form` + `GlobalKey<FormState>` + `AppTextField` + `AppButton(loading: _loading)`.
- الأخطاء: `on ApiException catch (e) { showAppSnack(context, e.message, error: true); }`.
- النجاح: `showAppSnack(...); Navigator.pop(context);`.
- الصور عبر `image_picker` مع `maxWidth: 1600, imageQuality: 80`.
- الإرسال من خلال الـ repository الجاهز (اللي بيبني FormData).

## التحقق من تسجيل الدخول

- الإضافة: زر الـ FAB يظهر بس لو `AppState.I.isLoggedIn`.
- التقييم/الإبلاغ: لو مش مسجل → زر نصي "سجل دخول" يفتح `Routes.phoneLogin`.

## أسماء الكلاسات المطلوبة (الراوتر مستنيها بالظبط)

كل اسم كلاس يجب أن يطابق ما هو مسجل في `core/router.dart`. تحقق منه قبل ما تكتب.
