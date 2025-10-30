# تاريخ المستودع

يوثق هذا المستند ثلاث نسخ رئيسية من ملف README لعميل iOS: تحديث iOS 18 (الوسم `ios18-modernization`)، تحديث iOS 14 (`ios14-refresh`) والإصدار الأصلي Objective-C `cfbf1b3` (2015-02-04).

## 2025-10-29 | ios18-modernization

### تحديث iOS 18 / Xcode 16
هذا الإصدار يرفع WebApiClient إلى iOS 18 مع الحفاظ على الكود الرئيسي بـ Objective-C ونقل المنطق المشترك إلى Swift Package Manager:

- إضافة حزمتَي Swift `WebApiClientShared` (لقطات الفواتير، جسر Objective-C/Swift، تخزين App Group) و`InvoiceSummaryWidgets` (AppIntents، موفر الخط الزمني، واجهات SwiftUI).
- توفير ويدجت تفاعلي جديد لنظام iOS 17+ يتيح وضع علامة «تم السداد» من الشاشة الرئيسية مع استمرار التوافق مع تنسيق UserDefaults القديم.
- جسر Objective-C جديد `WACWidgetBridge` لتسلسل الفواتير وإعادة تحميل الجداول الزمنية عبر `WidgetCenter`.
- تحديث توثيق README الجذري وREADME الخاص بـ WebApiClient لشرح دمج SwiftPM، إعداد App Group، وتكوين مساحة عمل Xcode 16.
- إضافة اختبارات SwiftPM (`WidgetSummaryStoreTests`) لضمان ثبات تنسيق البيانات المشتركة.

#### تعليمات أساسية
- افتح `Package.swift` في Xcode 16 لتحميل الحزم المضافة ثم اربط هدف التطبيق Objective-C الحالي.
- اضبط معرّف App Group مشتركًا بين التطبيق والويدجت وحدّث `kWidgetSuiteName` داخل `Utilities/WACWidgetBridge.m`.
- أعد بناء التطبيق (يُوصى باستهداف iOS 15 كحد أدنى مع SDK iOS 18) وتحقق من الويدجت التفاعلي على محاكي iOS 17/18.
- شغّل `swift test` أو اختصار `⌘U` لتشغيل اختبارات SwiftPM قبل النشر.

## 2020-09-18 | ios14-refresh

### الترقية إلى iOS 14
يحدّث هذا الإصدار WebApiClient إلى iOS 14 مع الحفاظ على الكود الرئيس في Objective-C:

- ترقية الهدف الرئيسي إلى iOS 14 وXcode 12.
- إضافة امتداد WidgetKit مبني بـ SwiftUI ("الفواتير المستحقة") يعيد استخدام التخزين المؤقت المحلي.
- تعريف فئات App Library والإجراءات السريعة الديناميكية داخل `Info.plist`.
- تحديث رسائل الخصوصية (`NSCameraUsageDescription`، `NSMicrophoneUsageDescription`، `NSPhotoLibraryUsageDescription`، `NSPhotoLibraryAddUsageDescription`) ودعم الموقع منخفض الدقة.
- تنظيف السجلات الحساسة للامتثال لمتطلبات تقارير الخصوصية لعام 2020.

#### إرشادات أساسية
- أنشئ أو حدّث مشروع Xcode 12 (هدف iOS 14) ثم اربط مجلدات Objective-C الموجودة.
- أضف هدفًا جديدًا لامتداد WidgetKit باسم `InvoiceSummaryWidget` وشارك البيانات عبر App Group أو UserDefaults مشتركة.
- راجع `UIApplicationSceneManifest` و`UIApplicationSupportsMultipleScenes` وبيانات App Library داخل `Resources/Info.plist`.
- اختبر التطبيق والامتداد على محاكي iOS 14 (Command+R ثم أضف الودجت من شاشة البداية).

## 2015-02-04 | cfbf1b3

### WebApiClient (Objective-C)
يعكس هذا العميل iOS أهم وظائف تطبيق "WebApiClient" على أندرويد:

- مصادقة OAuth2 (منح كلمة المرور) مع تخزين محلي داخل `WACTokenStore`.
- إعداد عنوان الـ API الأساسي عبر `WACApiConfigStore`.
- عمليات CRUD للعملاء، المنتجات، الفواتير وبنود الفواتير.
- تصفح فواتير العميل مع تحديث يدوي (`UIRefreshControl`).
- تخزين مؤقت JSON دون اتصال محفوظ على القرص بواسطة `WACLocalCacheStore` ويغذي `WACDataRepository`.

#### هيكل المشروع
```
WebApiClient/
??? WebApiClient/               # كود Objective-C (AppDelegate، الخدمات، الواجهة)
?   ??? Controllers/            # UIViewController وUITableViewController
?   ??? Models/                 # نماذج الأعمال (العملاء، المنتجات، الفواتير)
?   ??? Services/               # الوصول الشبكي (NSURLSession) والمستودع
?   ??? Stores/                 # التوكن، إعدادات الـ API، التخزين المؤقت دون اتصال
?   ??? Utilities/              # المنسق وإعدادات المصادقة
??? Resources/
    ??? Info.plist              # إعدادات التطبيق
```

> مهم: لا يحتوي المستودع على ملف `.xcodeproj` جاهز. أنشئ مشروع iOS "App" (Objective-C) يستهدف iOS ‎8.0‎ أو أحدث في Xcode ‎6.x‎ ثم أضف جميع ملفات ‎`.m/.h`‎ المذكورة أعلاه. تأكد من:
>
> - استبدال `AppDelegate` و`main.m` المولدين بالملفات المتاحة في المستودع.
> - إضافة `UIKit.framework` و`Foundation.framework` إذا لزم الأمر.
> - الإشارة إلى `INFOPLIST_FILE` في `Resources/Info.plist`.
>

#### المتطلبات المسبقة
- Xcode ‎6.3‎ (أو أي إصدار ‎6.x‎) مع iOS SDK ‎8.3‎.
- Objective-C مع تفعيل ARC.
- بدون اعتمادات خارجية (استخدام `NSURLSession` وUIKit المدمجين فقط).

#### الإعداد
1. افتح مشروع Xcode الجديد وتحقق من عنوان الـ API الافتراضي داخل `WACApiConfigStore` (`http://10.0.2.2:5000/`).
2. حدّث ثوابت المصادقة (authority، client_id، resource) داخل `Utilities/WACAuthConfiguration.m` إذا لزم الأمر.
3. ابنِ للتشغيل على محاكي iOS ‎8.3‎ ثم نفّذ. تتيح شاشة تسجيل الدخول تعديل عنوان الـ API وإدخال بيانات الاعتماد.

#### قيود معروفة
- يجب إنشاء ملف مشروع Xcode يدويًا (انظر الملاحظة أعلاه).
- تم بناء الواجهة كاملة باستخدام `UIView`/`UITableView`.
- اختيار المنتجات عند إضافة بند فاتورة يتطلب إدخال المرجع يدويًا.
- يعتمد التخزين المؤقت دون اتصال على ملفات JSON بسيطة (بدون Core Data) لتفادي الاعتمادات الإضافية.
- لا توجد اختبارات آلية مرفقة.

#### تحقق سريع
- البناء: Xcode ‎6.x‎، هدف iOS ‎8.0‎، المعماريات i386/x86_64 (محاكي)، الأمر `Command+B`.
- التشغيل: تظهر شاشة تسجيل الدخول ويمكن الوصول إلى إعداد الـ API عبر زر "Configurer l'URL de l'API".
