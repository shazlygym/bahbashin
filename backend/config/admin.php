<?php

/*
|--------------------------------------------------------------------------
| إعدادات لوحة تحكم الأدمن
|--------------------------------------------------------------------------
| كل موديول بيوصف هنا: الموديل، الحقول، أعمدة القائمة، وحقول البحث.
| لوحة التحكم بتبني نفسها تلقائيًا على هذا الإعداد (ModuleCrudController).
*/

return [

    'title' => 'بهبشين - لوحة التحكم',

    'modules' => [

        'news' => [
            'label' => 'الأخبار',
            'icon' => 'news',
            'model' => App\Models\News::class,
            'with' => [],
            'search' => ['title'],
            'fields' => [
                'title' => ['label' => 'عنوان الخبر', 'type' => 'text', 'rules' => 'required|max:200', 'list' => true],
                'body' => ['label' => 'نص الخبر', 'type' => 'textarea', 'rules' => 'required'],
                'image' => ['label' => 'صورة الغلاف', 'type' => 'image'],
                'is_pinned' => ['label' => 'مثبت في الأول', 'type' => 'boolean', 'list' => true],
                'published_at' => ['label' => 'تاريخ النشر', 'type' => 'datetime-local', 'rules' => 'nullable|date', 'list' => true],
            ],
        ],

        'quran-teachers' => [
            'label' => 'محفظي القرآن',
            'icon' => 'book',
            'model' => App\Models\QuranTeacher::class,
            'with' => [],
            'search' => ['name'],
            'fields' => [
                'name' => ['label' => 'الاسم', 'type' => 'text', 'rules' => 'required|max:150', 'list' => true],
                'phone' => ['label' => 'رقم الهاتف', 'type' => 'text', 'rules' => 'required|max:20', 'list' => true],
                'gender' => ['label' => 'النوع', 'type' => 'select', 'options' => ['male' => 'معلم', 'female' => 'معلمة'], 'default' => 'male'],
                'type' => ['label' => 'التصنيف', 'type' => 'select', 'options' => ['teacher' => 'معلم تحفيظ', 'hafiz' => 'حافظ'], 'default' => 'teacher', 'list' => true],
                'place' => ['label' => 'المكان (المسجد...)', 'type' => 'text', 'list' => true],
                'notes' => ['label' => 'ملاحظات', 'type' => 'textarea'],
                'is_active' => ['label' => 'نشط', 'type' => 'boolean', 'default' => true],
            ],
        ],

        'doctors' => [
            'label' => 'الأطباء',
            'icon' => 'doctor',
            'model' => App\Models\Doctor::class,
            'with' => [],
            'search' => ['name', 'specialty'],
            'fields' => [
                'name' => ['label' => 'اسم الطبيب', 'type' => 'text', 'rules' => 'required|max:150', 'list' => true],
                'specialty' => ['label' => 'التخصص', 'type' => 'text', 'rules' => 'required|max:100', 'list' => true],
                'clinic_name' => ['label' => 'اسم العيادة', 'type' => 'text'],
                'phone' => ['label' => 'رقم الهاتف', 'type' => 'text', 'rules' => 'required|max:20', 'list' => true],
                'address' => ['label' => 'العنوان', 'type' => 'text'],
                'appointment_note' => ['label' => 'مواعيد العيادة', 'type' => 'textarea'],
                'is_active' => ['label' => 'نشط', 'type' => 'boolean', 'default' => true],
            ],
        ],

        'craftsmen' => [
            'label' => 'الحرفيين',
            'icon' => 'tools',
            'model' => App\Models\Craftsman::class,
            'with' => [],
            'search' => ['name', 'craft'],
            'fields' => [
                'name' => ['label' => 'الاسم', 'type' => 'text', 'rules' => 'required|max:150', 'list' => true],
                'craft' => ['label' => 'الحرفة (سباك/كهربائي...)', 'type' => 'text', 'rules' => 'required|max:100', 'list' => true],
                'phone' => ['label' => 'رقم الهاتف', 'type' => 'text', 'rules' => 'required|max:20', 'list' => true],
                'description' => ['label' => 'الوصف', 'type' => 'textarea'],
                'address' => ['label' => 'العنوان', 'type' => 'text'],
                'image' => ['label' => 'الصورة', 'type' => 'image'],
                'is_active' => ['label' => 'نشط', 'type' => 'boolean', 'default' => true, 'list' => true],
            ],
        ],

        'drivers' => [
            'label' => 'السواقين',
            'icon' => 'car',
            'model' => App\Models\Driver::class,
            'with' => [],
            'search' => ['name', 'vehicle_type'],
            'fields' => [
                'name' => ['label' => 'الاسم', 'type' => 'text', 'rules' => 'required|max:150', 'list' => true],
                'vehicle_type' => ['label' => 'نوع المركبة', 'type' => 'text', 'rules' => 'required|max:100', 'list' => true],
                'phone' => ['label' => 'رقم الهاتف', 'type' => 'text', 'rules' => 'required|max:20', 'list' => true],
                'areas' => ['label' => 'المناطق', 'type' => 'text', 'list' => true],
                'price_note' => ['label' => 'ملاحظة السعر', 'type' => 'text'],
                'description' => ['label' => 'الوصف', 'type' => 'textarea'],
                'is_active' => ['label' => 'نشط', 'type' => 'boolean', 'default' => true],
            ],
        ],

        'shops' => [
            'label' => 'الخدمات والمحلات',
            'icon' => 'store',
            'model' => App\Models\Shop::class,
            'with' => ['category'],
            'search' => ['name', 'owner_name'],
            'fields' => [
                'name' => ['label' => 'اسم المحل', 'type' => 'text', 'rules' => 'required|max:150', 'list' => true],
                'category_id' => [
                    'label' => 'التصنيف', 'type' => 'select_model',
                    'model' => App\Models\Category::class, 'where' => ['type' => 'shop'],
                    'list' => true, 'relation' => 'category',
                ],
                'owner_name' => ['label' => 'اسم صاحب المحل', 'type' => 'text'],
                'phone' => ['label' => 'رقم الهاتف', 'type' => 'text', 'rules' => 'required|max:20', 'list' => true],
                'address' => ['label' => 'العنوان', 'type' => 'text'],
                'description' => ['label' => 'الوصف', 'type' => 'textarea'],
                'image' => ['label' => 'الصورة', 'type' => 'image'],
                'is_active' => ['label' => 'نشط', 'type' => 'boolean', 'default' => true],
            ],
        ],

        'transports' => [
            'label' => 'المواصلات',
            'icon' => 'bus',
            'model' => App\Models\Transport::class,
            'with' => [],
            'search' => ['line_name', 'from_place', 'to_place'],
            'fields' => [
                'line_name' => ['label' => 'اسم الخط', 'type' => 'text', 'rules' => 'required|max:150', 'list' => true],
                'from_place' => ['label' => 'من', 'type' => 'text', 'rules' => 'required|max:100', 'list' => true],
                'to_place' => ['label' => 'إلى', 'type' => 'text', 'rules' => 'required|max:100', 'list' => true],
                'times' => ['label' => 'المواعيد', 'type' => 'textarea', 'rules' => 'required', 'list' => true],
                'days' => ['label' => 'الأيام', 'type' => 'text'],
                'price' => ['label' => 'السعر', 'type' => 'number', 'rules' => 'nullable|numeric|min:0'],
                'phone' => ['label' => 'رقم للتواصل', 'type' => 'text', 'rules' => 'nullable|max:20'],
                'notes' => ['label' => 'ملاحظات', 'type' => 'textarea'],
                'is_active' => ['label' => 'نشط', 'type' => 'boolean', 'default' => true],
            ],
        ],

        'library-items' => [
            'label' => 'المكتبة الخدمية',
            'icon' => 'library',
            'model' => App\Models\LibraryItem::class,
            'with' => ['user'],
            'search' => ['title', 'author'],
            'fields' => [
                'title' => ['label' => 'العنوان', 'type' => 'text', 'rules' => 'required|max:150', 'list' => true],
                'author' => ['label' => 'المؤلف', 'type' => 'text'],
                'kind' => ['label' => 'النوع', 'type' => 'select', 'options' => ['book' => 'كتاب', 'memo' => 'مذكرة', 'other' => 'أخرى'], 'default' => 'book', 'list' => true],
                'stage' => ['label' => 'المرحلة / الصف', 'type' => 'text', 'list' => true],
                'subject' => ['label' => 'المادة', 'type' => 'text'],
                'availability' => ['label' => 'متاح لـ', 'type' => 'select', 'options' => ['borrow' => 'استعارة', 'sale' => 'بيع', 'both' => 'استعارة وبيع'], 'default' => 'borrow'],
                'price' => ['label' => 'السعر', 'type' => 'number', 'rules' => 'nullable|numeric|min:0'],
                'phone' => ['label' => 'رقم للتواصل', 'type' => 'text', 'rules' => 'nullable|max:20'],
                'status' => ['label' => 'الحالة', 'type' => 'select', 'options' => ['available' => 'متاح', 'unavailable' => 'غير متاح'], 'default' => 'available', 'list' => true],
                'image' => ['label' => 'الصورة', 'type' => 'image'],
                'notes' => ['label' => 'ملاحظات', 'type' => 'textarea'],
            ],
        ],

        'ads' => [
            'label' => 'الإعلانات',
            'icon' => 'megaphone',
            'model' => App\Models\Ad::class,
            'with' => ['category', 'user'],
            'search' => ['title'],
            'fields' => [
                'title' => ['label' => 'العنوان', 'type' => 'text', 'rules' => 'required|max:150', 'list' => true],
                'body' => ['label' => 'التفاصيل', 'type' => 'textarea', 'rules' => 'required'],
                'category_id' => [
                    'label' => 'التصنيف', 'type' => 'select_model',
                    'model' => App\Models\Category::class, 'where' => ['type' => 'ad'],
                    'list' => true, 'relation' => 'category',
                ],
                'price' => ['label' => 'السعر', 'type' => 'number', 'rules' => 'nullable|numeric|min:0'],
                'phone' => ['label' => 'رقم للتواصل', 'type' => 'text', 'rules' => 'nullable|max:20'],
                'place' => ['label' => 'المكان', 'type' => 'text'],
                'is_featured' => ['label' => 'مميز (يظهر أولًا)', 'type' => 'boolean', 'list' => true],
            ],
        ],

        'lost-items' => [
            'label' => 'المفقودات',
            'icon' => 'search',
            'model' => App\Models\LostItem::class,
            'with' => ['user'],
            'search' => ['title'],
            'fields' => [
                'title' => ['label' => 'العنوان', 'type' => 'text', 'rules' => 'required|max:150', 'list' => true],
                'type' => ['label' => 'الحالة', 'type' => 'select', 'options' => ['lost' => 'مفقود', 'found' => 'معاين'], 'default' => 'lost', 'list' => true],
                'kind' => ['label' => 'النوع', 'type' => 'select', 'options' => ['item' => 'شيء', 'animal' => 'حيوان'], 'default' => 'item'],
                'description' => ['label' => 'الوصف', 'type' => 'textarea', 'rules' => 'required'],
                'place' => ['label' => 'المكان', 'type' => 'text', 'list' => true],
                'lost_date' => ['label' => 'تاريخ الفقد / العثور', 'type' => 'date'],
                'phone' => ['label' => 'رقم للتواصل', 'type' => 'text', 'rules' => 'nullable|max:20'],
                'status' => ['label' => 'الحالة', 'type' => 'select', 'options' => ['open' => 'مفتوح', 'closed' => 'مغلق'], 'default' => 'open', 'list' => true],
            ],
        ],

        'deaths' => [
            'label' => 'الوفيات',
            'icon' => 'users',
            'model' => App\Models\Death::class,
            'with' => ['user'],
            'search' => ['deceased_name'],
            'fields' => [
                'deceased_name' => ['label' => 'اسم المتوفى', 'type' => 'text', 'rules' => 'required|max:150', 'list' => true],
                'age' => ['label' => 'السن', 'type' => 'number', 'rules' => 'nullable|integer|min:0|max:150'],
                'death_date' => ['label' => 'تاريخ الوفاة', 'type' => 'date', 'list' => true],
                'funeral_time' => ['label' => 'وقت صلاة الجنازة', 'type' => 'text'],
                'funeral_mosque' => ['label' => 'مسجد الجنازة', 'type' => 'text'],
                'burial_place' => ['label' => 'مكان الدفن', 'type' => 'text'],
                'condolence_place' => ['label' => 'مكان العزاء', 'type' => 'text', 'list' => true],
                'condolence_from' => ['label' => 'العزاء من', 'type' => 'date'],
                'condolence_to' => ['label' => 'العزاء إلى', 'type' => 'date'],
                'family_note' => ['label' => 'أفراد الأسرة', 'type' => 'textarea'],
                'notes' => ['label' => 'ملاحظات', 'type' => 'textarea'],
            ],
        ],

        'delivery-orders' => [
            'label' => 'طلبات الدليفري',
            'icon' => 'delivery',
            'model' => App\Models\DeliveryOrder::class,
            'with' => ['user', 'shop'],
            'search' => ['items', 'address'],
            'status_notify' => true, // تغيير الحالة يبعت إشعار لصاحب الطلب
            'fields' => [
                'items' => ['label' => 'الطلب', 'type' => 'textarea', 'rules' => 'required', 'list' => true],
                'address' => ['label' => 'العنوان', 'type' => 'text', 'rules' => 'required', 'list' => true],
                'phone' => ['label' => 'رقم الهاتف', 'type' => 'text', 'rules' => 'required|max:20'],
                'status' => ['label' => 'حالة الطلب', 'type' => 'select', 'options' => ['pending' => 'قيد المراجعة', 'accepted' => 'مقبول', 'on_the_way' => 'في الطريق', 'delivered' => 'تم التوصيل', 'cancelled' => 'ملغي'], 'default' => 'pending', 'list' => true],
                'total_price' => ['label' => 'الإجمالي', 'type' => 'number', 'rules' => 'nullable|numeric|min:0'],
                'notes' => ['label' => 'ملاحظات', 'type' => 'textarea'],
            ],
        ],

        'categories' => [
            'label' => 'التصنيفات',
            'icon' => 'tags',
            'model' => App\Models\Category::class,
            'with' => [],
            'search' => ['name'],
            'fields' => [
                'name' => ['label' => 'الاسم', 'type' => 'text', 'rules' => 'required|max:100', 'list' => true],
                'type' => ['label' => 'النوع', 'type' => 'select', 'options' => ['shop' => 'محلات', 'ad' => 'إعلانات', 'library' => 'مكتبة', 'lost' => 'مفقودات'], 'rules' => 'required', 'list' => true],
                'is_active' => ['label' => 'نشط', 'type' => 'boolean', 'default' => true, 'list' => true],
            ],
        ],
    ],

    /* أسماء حالات الطلب للعرض */
    'delivery_statuses' => [
        'pending' => 'قيد المراجعة',
        'accepted' => 'مقبول',
        'on_the_way' => 'في الطريق',
        'delivered' => 'تم التوصيل',
        'cancelled' => 'ملغي',
    ],
];
