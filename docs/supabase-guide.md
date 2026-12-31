# دليل إدارة محتوى متجر ريماس لاند من Supabase

> **حالة التشغيل الحالية:** التطبيق يعمل حالياً بوضع **Offline-First SQLite (Drift)** عند الإقلاع في `lib/main.dart`. جميع خدمات المزامنة (`SupabaseSyncService`, `SupabaseProductsService`, `SupabaseConfig`) جاهزة ومختبرة (`test/database/supabase_sync_and_offline_test.dart`) ويمكن تفعيلها عند ربط السيرفر.

الدليل ده بيشرحلك بالخطوات إزاي تدير المنتجات، الأسعار، البانرات، العروض، الأقسام، وأكواد الخصم من لوحة تحكم Supabase مباشرة من غير أي تعديل في كود التطبيق.

> **ملاحظة مهمة:** كل صور التطبيق مرفوعة في **Storage → Bucket: `images`**. علشان تاخد رابط أي صورة: افتح الصورة في Storage واضغط **Copy URL** وحطه في خانة `image_url`.

---

## 1. إزاي تشوف كل المنتجات والأسعار في جدول واحد (`admin_catalog`)
بدل ما تفتح أكتر من جدول، افتح **Table Editor → Views → `admin_catalog`** (أو من SQL Editor: `select * from public.admin_catalog;`).
هتلاقي فيه: اسم المنتج، القسم (`category` و `category_slug`)، البراند، الحجم/الوزن (`label` و `label_ar`)، السعر، السعر القديم، المخزون (`stock`)، حالة التفعيل، والشارات والـ flags.

---

## 2. إزاي تضيف منتج جديد (بالحجم/السعر والصورة)
أي منتج لازم يكون ليه **صف في `products`** + **صف واحد على الأقل في `product_variants`** (من غير `variant` شغّال، التطبيق مش هيعرض المنتج!).

1. **ارفع الصورة**: افتح **Storage → `images`**، ارفع الصورة (مثلاً جوّا `images/Photos/`)، وانسخ الـ Public URL.
2. **أضف المنتج** في **Table Editor → `products`**:
   - `category_id`: اختر القسم المناسب.
   - `brand_id`: اختر البراند (مثلاً `Remas Lab`).
   - `name_en` / `name_ar`: اسم المنتج بالإنجليزي والعربي.
   - `subtitle_en` / `subtitle_ar`: سطر وصف قصير (مثل `250g Jar` / `برطمان ٢٥٠ جم`).
   - `description_en` / `description_ar`: الوصف الكامل.
   - `farm_label_en` / `farm_label_ar`: مثلاً `Remas Land · Natural` / `ريماس لاند · طبيعي`.
   - `badge_text_en` / `badge_text_ar` (اختياري): مثل `NEW` أو `-15%`، و`badge_tone` (`primary` أو `amber` أو `softBlue`).
   - `image_url`: رابط الصورة اللي نسخته.
   - **الـ Flags** (فعّل اللي يناسبك): `is_spotlight`, `is_popular`, `is_new_arrival`, `is_special_offer`, `is_pairing_suggestion`.
   - `rating` و `review_count`: سيبهم فاضيين (`NULL`) لو مفيش تقييمات حقيقية — التطبيق هيخفي النجوم تلقائياً.
   - `is_active`: خليه `true`.
3. **أضف الحجم والسعر** في **Table Editor → `product_variants`**:
   - `product_id`: اختر المنتج اللي لسه ضايفه.
   - `label` / `label_ar`: مثلاً `500g Tub` / `عبوة ٥٠٠ جم`.
   - `price`: السعر الحالي **بالجنيه** (مثلاً `65.00`).
   - `old_price`: السعر قبل الخصم (اختياري — لو أعلى من `price` بيظهر مشطوب).
   - `stock`: الكمية المتاحة.
   - `sort_order`: ترتيب الظهور (`1`, `2`...).
   - `is_default`: خليه `true` لأول/أهم حجم (مسموح بـ `is_default = true` واحد بس لكل منتج).
   - `is_active`: `true`.

> لو أضفت للمنتج **أكتر من `variant` شغّال**، شاشة تفاصيل المنتج هتعرضهم أوتوماتيك كاختيارات حقيقية بالـ `label_ar` وأسعارها الحقيقية.

---

## 3. إزاي تغيّر سعر أو تعمل خصم على منتج
1. افتح **Table Editor → `product_variants`** ودور على `product_id` بتاع المنتج.
2. عدّل:
   - **`price`**: حط السعر الجديد (بالجنيه).
   - **`old_price`**: حط السعر القديم (لو عايز يظهر خصم مشطوب). لو مفيش خصم، سيب `old_price` فاضي (`NULL`).
3. (اختياري) في جدول **`products`**:
   - فعّل `is_special_offer = true` لو عايزه يظهر في صفحة **العروض (`offers`)**.
   - اكتب نص الشارة في `badge_text_en` / `badge_text_ar` (مثلاً `-20%` / `خصم ٢٠٪`).

---

## 4. إزاي تخفي منتج (من غير ما تمسحه)
**بلاش تعمل Delete** للمنتجات علشان سلة وطلبات العملاء القديمة متتأثرش.
- افتح **Table Editor → `products`** → افتح صف المنتج → غيّر **`is_active`** إلى `false`.
- أو لإخفاء حجم واحد فقط من المنتج: غيّر **`is_active = false`** في `product_variants`.

---

## 5. إزاي تضيف بانر أو كارت عرض (`home_banners`)
افتح **Table Editor → `home_banners`** وأضف صف جديد:
- **`banner_type`** (بيحدد مكانه في الصفحة الرئيسية):
  - `cover`: الكاروسيل العلوي (*Discover Our New Products*). يفضل تحط `background_image_url` (خلفية الكارت) + `image_url` (صورة المنتج) + `discount_color_hex` (مثلاً `#E0A839`).
  - `offer_card`: كروت قسم **New Offers**. حط `image_url` (والـ `rating` سيبه `NULL` لو مفيش تقييم).
  - `deal` أو `hero`: بانرات العروض/الباقات.
- **`title` / `title_ar`** و **`subtitle` / `subtitle_ar`**: العنوان والوصف.
- **`badge_text_en` / `badge_text_ar`**: نص الشارة (مثل `25% OFF`).
- **`cta_label_en` / `cta_label_ar`**: نص الزرار (مثل `Buy Now` / `اشترِ الآن`).
- **`target_category_slug`**: القسم اللي البانر يفتح عليه عند الضغط:
  - اكتب slug القسم (مثل `cheese`, `milk`, `desserts`)،
  - أو اكتب **`all`** لفتح كل المنتجات،
  - أو اكتب **`offers`** لفتح صفحة العروض.
- **`starts_at` / `ends_at`** (اختياري): وقت بداية ونهاية العرض. لو فاضيين، البانر شغال دايماً طالما `is_active = true`.

---

## 6. إزاي تضيف قسم جديد (`categories`)
افتح **Table Editor → `categories`**:
- اكتب **`name_en`** (مثل `Ghee & Oils`) و **`name_ar`**.
- **سيب خانة `slug` فاضية** — قاعدة البيانات فيها Trigger بيولد الـ `slug` أوتوماتيك من `name_en` (ومضمون إنه ميتكررش).
- حط `image_url`, `subtitle_en/ar`, `sort_order`, وحدد `is_explore_featured` و `is_trending` و `is_active = true`.

---

## 7. إزاي تضيف كود خصم (`promo_codes`)
افتح **Table Editor → `promo_codes`**:
- **`code`**: اكتب الكود بحروف كبيرة (مثل `RAMADAN20`).
- **`title_en` / `title_ar`** و **`description_en` / `description_ar`**: الاسم والوصف.
- **`discount_type`**:
  - `percent`: نسبة مئوية (`discount_value` من `1` إلى `100`).
  - `fixed`: مبلغ ثابت **بالقرش** (`100` قرش = `1` جنيه، يعني خصم 50 جنيه = `5000`).
- **`min_order_piasters`**: الحد الأدنى للطلب **بالقرش** (مثلاً `15000` = 150 جنيه).
- **`is_listed`**:
  - `true`: يظهر في صفحة أكواد الخصم في التطبيق (عبر دالة `get_active_promos()`).
  - `false`: كود سري/خاص مش بيظهر في القائمة (للاستخدام وقت الدفع فقط لاحقاً).
- **`is_active`**: `true` (ويمكن تحديد `starts_at` / `ends_at`).

---

## 8. إزاي تغيّر رسوم التوصيل أو نصوص البحث والتوصيل (`app_settings`)
افتح **Table Editor → `app_settings`** وعدّل الـ `value` (بصيغة JSON) للمفاتيح المسموح بها فقط:
- **`delivery_fee_piasters`**: رقم بالقرش (مثلاً `2500` = 25 جنيه). *(للعرض فقط — الإجمالي الحقيقي بيتحسب على السيرفر لاحقاً)*.
- **`cold_packaging_fee_piasters`**: رقم بالقرش (مثلاً `1000` = 10 جنيه). *(للعرض فقط)*.
- **`popular_search_tags`**: `{"en": ["Milk", "Cheese", ...], "ar": ["لبن", "جبنة", ...]}`.
- **`morning_delivery_text`**: `{"en": "MORNING DELIVERY ACTIVE", "ar": "التوصيل الصباحي مفعّل"}`.
- **`dairy_tagline`**: `{"title_en": "...", "title_ar": "...", "description_en": "...", "description_ar": "..."}`.

> لا تغيّر أسماء المفاتيح (`key`) ولا تخلي `is_public = false` للمفاتيح دي، وإلا التطبيق هيرجع للقيم الافتراضية المحلية.

---

## 9. ليه منتج ممكن ميظهرش في التطبيق؟ (Checklist)
راجع النقاط دي بالترتيب:
1. هل **`products.is_active = true`**؟
2. هل المنتج ليه **صف واحد على الأقل في `product_variants`** فيه **`is_active = true`**؟ *(لو مفيش ولا variant شغّال، المزامنة بتتجاهل المنتج).*
3. هل القسم بتاعه في **`categories` فيه `is_active = true`**؟
4. لو عايزه يظهر في **Popular** في الرئيسية: هل `is_popular = true`؟
5. لو عايزه يظهر في **العروض (`offers`)**: هل `is_special_offer = true` أو `old_price > price` في الـ `variant`؟
6. هل عملت **Pull-to-refresh** في الرئيسية أو فتحت التطبيق من جديد وهو متصل بالإنترنت؟
7. لو الصورة مش ظاهرة: تأكد إن `image_url` هو Public URL شغّال من Bucket `images` مش مسار ملف محلي.
