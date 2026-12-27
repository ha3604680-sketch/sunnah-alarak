# متجر سُنَّة الأراك (Sunnah Al-Arak) — تطبيق Flutter إنتاجي + Firebase + Cloud Build

تطبيق متجر إلكتروني متكامل لنظامي **Android** و **iOS** مبني بـ **Flutter (Clean Architecture + Riverpod)** وقاعدة بيانات **Firebase (Firestore + Auth + Cloud Functions + FCM + Storage)** مع دعم كامل للتعريب (`AR RTL` افتراضي / `EN LTR`) والفوترة الضريبية السعودية **ZATCA** ولوحة تحكم إدارية شاملة.

---

## بيانات الإدارة المعتمدة
- **واتساب الإدارة:** `0511595902` (`+966511595902`)
- **البريد الإلكتروني للإدارة:** `h0541164191@gmail.com`

---

## هيكلة المشروع

```text
├── lib/
│   ├── main.dart                     # نقطة التشغيل والتهيئة الآمنة لـ Firebase و FCM
│   ├── app.dart                      # MaterialApp + RTL/LTR + الثيم المخصص
│   ├── firebase_options.dart         # إعدادات ربط Firebase (يُستبدل بـ flutterfire configure)
│   ├── core/                         # الألوان، الثيم، التعريب AR/EN، المحولات الحسابية، ZATCA QR
│   ├── models/                       # نماذج البيانات ثنائية اللغة (name_ar/name_en, desc_ar/desc_en)
│   ├── services/                     # Firestore, Auth, Payment, PDF Invoice, FCM, GPS, CSV, Seed
│   ├── features/                     # شاشات العميل (Splash, Auth, Home, Details, Cart, Checkout, Orders, Settings, Legal)
│   └── admin_panel/                  # لوحة تحكم الإدارة المحمية (Dashboard, Products, Orders, Marketing, Settings, CRM)
├── cloud_functions/                  # Firebase Cloud Functions v2 (TypeScript / Node 20)
│   ├── src/index.ts                  # createOrder, createPaymentSession, paymentWebhook, Triggers, Broadcast
│   ├── src/utils/money.ts            # حسابات الهللة الدقيقة + ضريبة 15%
│   ├── src/utils/zatca.ts            # توليد QR بصيغة Base64 TLV
│   └── src/services/                 # WhatsApp API (Ultramsg/Meta) + Email (Resend/SMTP) + FCM
├── firestore.rules                   # قواعد حماية صارمة تمنع التلاعب بالأسعار أو دخول غير المصرح لهم
├── firestore.indexes.json            # الفهارس المركبة المطلوبة
├── storage.rules                     # قواعد رفع الصور للإدارة فقط
├── codemagic.yaml                    # إعداد البناء السحابي Android APK/AAB و iOS IPA
├── .github/workflows/cloud_build.yml # بناء سحابي مجاني عبر GitHub Actions
└── .env.example                      # قالب المفاتيح للعميل
```

---

## أولاً: أين تضع مفاتيح الـ API خطوة بخطوة

### 1. ربط Firebase
1. أنشئ مشروعاً جديداً في [Firebase Console](https://console.firebase.google.com/).
2. فعّل الخدمات التالية:
   - **Authentication:** `Phone` + `Email/Password` + `Anonymous` (لدعم الطلب السريع كزائر).
   - **Cloud Firestore:** أنشئ قاعدة البيانات ثم ارفع القواعد والفهارس:
     ```bash
     firebase deploy --only firestore:rules,firestore:indexes,storage
     ```
   - **Cloud Functions** و **Cloud Messaging (FCM)** و **Storage**.
3. أضف حساب المالك `h0541164191@gmail.com` في **Authentication** واجعل له `role: "admin"` داخل مستند `users/{uid}` في Firestore.
4. ضع بيانات مشروعك داخل [lib/firebase_options.dart](file:///c:/Users/hanizid/Desktop/سنة%20الاراك/lib/firebase_options.dart) (أو شغّل `flutterfire configure` في بيئة سحابية مثل GitHub Codespaces).

> **ملاحظة:** حتى قبل وضع مفاتيح Firebase، يعمل التطبيق فوراً في **وضع المعاينة (Preview Mode)** باستخدام البيانات الواقعية في `lib/services/seed_data.dart` لتتمكن من تجربة جميع الشاشات والسلة والفاتورة ولوحة التحكم. وعند ربط Firebase، اضغط زر **"تحميل بيانات أولية"** في لوحة التحكم لملء Firestore تلقائياً.

### 2. خرائط جوجل (Google Maps API)
- **Android:** ضع المفتاح في [android/app/src/main/AndroidManifest.xml](file:///c:/Users/hanizid/Desktop/سنة%20الاراك/android/app/src/main/AndroidManifest.xml) بدلاً من `AIzaSy_REPLACE_WITH_YOUR_GOOGLE_MAPS_KEY`.
- **iOS:** فعّل `GMSServices.provideAPIKey("YOUR_KEY")` في `ios/Runner/AppDelegate.swift` (بعد توليد مجلد `ios/` الكامل في البناء السحابي).

### 3. مفاتيح السيرفر (الواتساب + الإيميل + بوابة الدفع)
انسخ ملف [cloud_functions/.env.example](file:///c:/Users/hanizid/Desktop/سنة%20الاراك/cloud_functions/.env.example) إلى `cloud_functions/.env` وعبّئ القيم التالية (لا ترفع الملف الحقيقي إلى GitHub أبداً):

| الخدمة | المتغيرات المطلوبة |
| :--- | :--- |
| **واتساب الإدارة (Ultramsg)** | `WHATSAPP_PROVIDER=ultramsg`, `ULTRAMSG_INSTANCE_ID`, `ULTRAMSG_TOKEN` |
| **واتساب الإدارة (Meta Cloud API)** | `WHATSAPP_PROVIDER=meta`, `META_WA_PHONE_NUMBER_ID`, `META_WA_ACCESS_TOKEN` |
| **البريد الإلكتروني (Resend)** | `EMAIL_PROVIDER=resend`, `RESEND_API_KEY`, `EMAIL_FROM` |
| **البريد الإلكتروني (SMTP / Gmail)** | `EMAIL_PROVIDER=smtp`, `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS` |
| **الدفع الإلكتروني (Moyasar)** | `PAYMENT_PROVIDER=moyasar`, `MOYASAR_SECRET_KEY`, `MOYASAR_WEBHOOK_SECRET` |
| **الدفع الإلكتروني (Tap Payments)** | `PAYMENT_PROVIDER=tap`, `TAP_SECRET_KEY`, `TAP_WEBHOOK_SECRET` |

بعد ذلك ارفع الدوال السحابية:
```bash
cd cloud_functions
npm install
npm run build
firebase deploy --only functions
```
ثم انسخ رابط `paymentWebhook` الظاهر بعد النشر وضعه كـ **Webhook URL** داخل لوحة Moyasar أو Tap Payments لتأكيد المدفوعات تلقائياً (مدى / Apple Pay / Visa / MasterCard).

---

## ثانياً: البناء السحابي (Cloud Build) بدون تثبيت أي برامج ثقيلة على جهازك

### الخيار 1: GitHub Actions (مجاني لبناء Android APK و AAB)
1. ارفع المجلد بالكامل إلى مستودع خاص (Private Repository) على GitHub.
2. الملف [.github/workflows/cloud_build.yml](file:///c:/Users/hanizid/Desktop/سنة%20الاراك/.github/workflows/cloud_build.yml) جاهز سلفاً!
3. عند كل `push` على فرع `main` (أو تشغيل يدوي من تبويب **Actions**):
   - يُولّد ملفات Android/iOS الناقصة تلقائياً.
   - ينفّذ `flutter analyze` ويبني ملفات **`app-release.apk`** و **`app-release.aab`**.
   - يتحقق أيضاً من ترجمة TypeScript الخاصة بدوال `cloud_functions`.
4. حمّل ملف الـ APK أو AAB مباشرة من قسم **Artifacts**.

### الخيار 2: Codemagic (لبناء Android + iOS IPA على خوادم macOS السحابية)
1. اربط مستودع GitHub بحسابك في [Codemagic](https://codemagic.io/).
2. سيقرأ Codemagic ملف [codemagic.yaml](file:///c:/Users/hanizid/Desktop/سنة%20الاراك/codemagic.yaml) تلقائياً.
3. شغّل Workflow `android-release` لبناء APK/AAB، أو `ios-release` لبناء نسخة iOS على Mac سحابي (يُلزم ربط شهادة Apple Developer لتوقيع الـ IPA للنشر على App Store / TestFlight).

---

## الميزات الهندسية المنفذة (4 مراحل مكتملة)
1. **واجهات العميل والتعريب الكامل:** لوحة ألوان سُنَّة الأراك الدقيقة، خطوط Cairo/Inter، دعم RTL/LTR فوري ومحفوظ، Splash مع فحص الإنترنت والتحديث الإجباري، تسجيل دخول بالجوال السعودي + طلب كزائر، Home متجاوب، تفاصيل المنتج بمواصفات العود ومعرض صور قابل للتكبير، وصفحات قانونية قابلة للتعديل.
2. **السلة والضريبة والفوترة والدفع:** حسابات بالهللات الصحيحة (`toStringAsFixed(2)`)، شريط التوصيل المجاني، كوبونات بقيود صارمة (كوبون واحد فقط)، خريطة تفاعلية + GPS، ضريبة القيمة المضافة 15% (شاملة أو مضافة)، فاتورة PDF + QR مشفر بصيغة **ZATCA Base64 TLV**، حماية ضد تكرار الطلبات (`idempotencyKey`)، وتكامل Moyasar/Tap + الدفع عند الاستلام بحد أقصى ورسوم قابلة للتعديل.
3. **لوحة تحكم الإدارة:** إحصائيات يومية/شهرية وتنبيهات المخزون المنخفض، CRUD كامل للمنتجات والبانرات والكوبونات، إدارة الطلبات وتغيير الحالة وطباعة الفاتورة والواتساب المباشر، إعدادات الضريبة والتوصيل والدفع والإصدار، CRM مع تصدير CSV/Excel (متوافق مع العربية بـ UTF-8 BOM)، وأداة إرسال حملات جماعية (Push + Email).
4. **دوال السيرفر للإشعارات الآلية:** إعادة حساب الأسعار والتحقق من المخزون والكوبونات في السيرفر داخل Transaction، إشعار واتساب فوري للإدارة (`0511595902`)، بريد إلكتروني فوري للإدارة (`h0541164191@gmail.com`) وللعميل (وعند خروج الطلب للتوصيل)، إشعارات FCM صوتية فورية، وإرجاع المخزون تلقائياً عند الإلغاء.
