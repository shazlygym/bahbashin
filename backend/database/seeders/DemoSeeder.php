<?php

namespace Database\Seeders;

use App\Models\Ad;
use App\Models\Craftsman;
use App\Models\Death;
use App\Models\DeliveryOrder;
use App\Models\Doctor;
use App\Models\Driver;
use App\Models\LibraryItem;
use App\Models\LostItem;
use App\Models\News;
use App\Models\QuranTeacher;
use App\Models\Shop;
use App\Models\Transport;
use App\Models\User;
use Illuminate\Database\Seeder;

/**
 * بيانات تجريبية للتطوير - تعمل بـ: php artisan db:seed --class=DemoSeeder
 */
class DemoSeeder extends Seeder
{
    public function run(): void
    {
        $users = collect([
            ['name' => 'محمد عبد الله', 'phone' => '01000000001'],
            ['name' => 'أحمد السيد', 'phone' => '01000000002'],
            ['name' => 'فاطمة الزهراء', 'phone' => '01000000003'],
        ])->map(fn ($u) => User::updateOrCreate(
            ['phone' => $u['phone']],
            [...$u, 'phone_verified_at' => now()]
        ));

        $admin = User::where('phone', env('ADMIN_DEFAULT_PHONE', '01000000000'))->first()
            ?? User::where('role', 'admin')->first();

        // محفظي القرآن
        QuranTeacher::updateOrCreate(['phone' => '01011111111'], ['name' => 'الشيخ محمود إبراهيم', 'gender' => 'male', 'type' => 'teacher', 'place' => 'مسجد القرية الكبير']);
        QuranTeacher::updateOrCreate(['phone' => '01011111112'], ['name' => 'الشيخ حسن عوض', 'gender' => 'male', 'type' => 'hafiz', 'place' => 'تحفيظ المسجد العتيق']);
        QuranTeacher::updateOrCreate(['phone' => '01011111113'], ['name' => 'الأستاذة أمينة رمضان', 'gender' => 'female', 'type' => 'teacher', 'place' => 'حلقات النساء - دار القرآن']);

        // الأطباء
        Doctor::updateOrCreate(['phone' => '01022222221'], ['name' => 'د. كريم مصطفى', 'specialty' => 'باطنة وجهاز هضمي', 'clinic_name' => 'عيادة بهبشين الطبية', 'address' => 'شارع المحطة', 'appointment_note' => 'السبت - الأربعاء: 6م إلى 10م']);
        Doctor::updateOrCreate(['phone' => '01022222222'], ['name' => 'د. منى شعبان', 'specialty' => 'نساء وتوليد', 'clinic_name' => 'مركز السلام', 'address' => 'أول الشارع العام', 'appointment_note' => 'الأحد والخميس: 3م إلى 9م']);
        Doctor::updateOrCreate(['phone' => '01022222223'], ['name' => 'د. طارق فؤاد', 'specialty' => 'أسنان', 'clinic_name' => 'عيادة النيل لطب الأسنان', 'address' => 'الشارع الرئيسي جنب الصيدلية', 'appointment_note' => 'يومياً ما عدا الجمعة: 12م إلى 9م']);

        // الحرفيين
        $craftsmen = [
            ['name' => 'عم صابر السباك', 'craft' => 'سباك', 'phone' => '01033333331', 'description' => 'تمديدات مطابخ وحمامات وصيانة'],
            ['name' => 'عم سيد الكهربائي', 'craft' => 'كهربائي', 'phone' => '01033333332', 'description' => 'تمديدات جديدة وإصلاح أعطال'],
            ['name' => 'عم رمضان الحداد', 'craft' => 'حداد', 'phone' => '01033333333', 'description' => 'أبواب وشبابيك وسور'],
            ['name' => 'عم ناصر النجار', 'craft' => 'نجار', 'phone' => '01033333334', 'description' => 'مفروشات ومطابخ'],
        ];
        foreach ($craftsmen as $c) {
            Craftsman::updateOrCreate(['phone' => $c['phone']], $c);
        }

        // السواقين
        Driver::updateOrCreate(['phone' => '01044444441'], ['name' => 'عم عبد الحميد', 'vehicle_type' => 'توك توك', 'areas' => 'داخل القرية', 'price_note' => 'حسب المكان']);
        Driver::updateOrCreate(['phone' => '01044444442'], ['name' => 'عم حسين طلعت', 'vehicle_type' => 'سيارة خاصة', 'areas' => 'القرية - مدينة الخانكة', 'price_note' => '10 جنيه للشخص']);

        // المحلات
        $shopCat = \App\Models\Category::where('type', 'shop')->first();
        Shop::updateOrCreate(['phone' => '01055555551'], ['name' => 'بقالة السلام', 'category_id' => $shopCat?->id, 'owner_name' => 'عم رجب', 'address' => 'شارع السوق', 'description' => 'بقالة وسوبر ماركت - تسليم طلبات للبيت']);
        Shop::updateOrCreate(['phone' => '01055555552'], ['name' => 'محل الأمل للملابس', 'category_id' => $shopCat?->id, 'owner_name' => 'عم محسن', 'address' => 'الشارع العام', 'description' => 'ملابس رجالي ونسائي وأطفال']);

        // المواصلات
        Transport::updateOrCreate(['line_name' => 'بهبشين - القليوبية', 'from_place' => 'بهبشين', 'to_place' => 'بنها'], ['times' => "6:00ص - 9:00ص - 12:00م - 3:00م - 6:00م", 'days' => 'يومياً', 'price' => 15, 'phone' => '01066666661']);
        Transport::updateOrCreate(['line_name' => 'بهبشين - الخانكة', 'from_place' => 'بهبشين', 'to_place' => 'قليوب'], ['times' => "7:00ص - 2:00م - 7:00م", 'days' => 'يومياً ما عدا الجمعة', 'price' => 12, 'phone' => '01066666662']);

        // المكتبة
        LibraryItem::updateOrCreate(['title' => 'مذكرة رياضيات - أولى ثانوي'], ['user_id' => $users[0]->id, 'kind' => 'memo', 'stage' => 'أولى ثانوي', 'subject' => 'رياضيات', 'availability' => 'borrow', 'phone' => $users[0]->phone]);
        LibraryItem::updateOrCreate(['title' => 'كتاب الأحياء - ثانوية عامة'], ['user_id' => $users[1]->id, 'kind' => 'book', 'stage' => 'ثالثة ثانوي', 'subject' => 'أحياء', 'availability' => 'sale', 'price' => 50, 'phone' => $users[1]->phone]);

        // الأخبار (للأدمن)
        News::updateOrCreate(['title' => 'افتتاح صحة وحدة طب الأسرة الجديدة'], [
            'user_id' => $admin?->id ?? $users[0]->id,
            'body' => "افتتحت الوحدة الصحية الجديدة بالقرية بعد التجديد الكامل، وتعمل من 9 صباحًا حتى 9 مساءً يوميًا.\n\nالخدمات المتاحة: فحص عام، متابعة الأمراض المزمنة، وصرف الأدوية.",
            'published_at' => now()->subDay(),
        ]);
        News::updateOrCreate(['title' => 'ميعاد شحن المياه النظيفة الأسبوع القادم'], [
            'user_id' => $admin?->id ?? $users[0]->id,
            'body' => "تعلن الوحدة المحلية أن شحن المياه سيكون يوم الثلاثاء من الساعة 8 صباحًا أمام مسجد القرية.",
            'published_at' => now()->subDays(3),
        ]);

        // إعلانات
        Ad::updateOrCreate(['title' => 'تلاجة 14 قدم للبيع'], [
            'user_id' => $users[0]->id, 'body' => 'تلاجة مستعملة بحالة ممتازة، سبب البيع الترحيل.', 'price' => 3500,
            'phone' => $users[0]->phone, 'place' => 'جوار المسجد الكبير',
        ]);
        Ad::updateOrCreate(['title' => 'مطلوب عامل لمحل بقالة'], [
            'user_id' => $users[1]->id, 'body' => 'مطلوب عامل للمحل، الراتب والأكل على المحل، السن من 20 لـ 35 سنة.',
            'phone' => $users[1]->phone, 'place' => 'شارع السوق',
        ]);

        // المفقودات
        LostItem::updateOrCreate(['title' => 'محفظة كحلي بالسنين'], [
            'user_id' => $users[2]->id, 'type' => 'lost', 'kind' => 'item',
            'description' => 'ضاعت في طريق السوق يوم السبت، فيها بطاقات ومبالغ قليلة. لو حد لقاها يكلم على الرقم.',
            'place' => 'الطريق الرئيسي', 'lost_date' => now()->subDays(2), 'phone' => $users[2]->phone,
        ]);
        LostItem::updateOrCreate(['title' => 'شاة بنية بوشم أحمر'], [
            'user_id' => $users[1]->id, 'type' => 'found', 'kind' => 'animal',
            'description' => 'لقيت شاة بنية قرب الحقل، عليها شم أحمر في الرقبة، محفوظة عندي.',
            'place' => 'خلف حقول الشرق', 'lost_date' => now()->subDay(), 'phone' => $users[1]->phone,
        ]);

        // وفيات
        Death::updateOrCreate(['deceased_name' => 'المرحوم الحاج إبراهيم سليمان'], [
            'user_id' => $admin?->id ?? $users[0]->id,
            'death_date' => now()->subDays(2), 'age' => 78,
            'funeral_time' => 'بعد صلاة العصر', 'funeral_mosque' => 'مسجد القرية الكبير',
            'burial_place' => 'مقبرة القرية',
            'condolence_place' => 'منزل أولاد المرحوم - بجوار الصيدلية',
            'condolence_from' => now()->subDays(1), 'condolence_to' => now()->addDays(2),
        ]);

        // طلبات دليفري
        $shop = Shop::first();
        DeliveryOrder::updateOrCreate(['items' => 'كيلو سكر + 2 لتر زيت + عشرة أرغفة'], [
            'user_id' => $users[0]->id, 'shop_id' => $shop?->id, 'shop_name' => $shop?->name,
            'address' => 'الزاوية الشمالية - بيت عم مدحت', 'phone' => $users[0]->phone, 'status' => 'delivered',
            'total_price' => 210,
        ]);
    }
}
