# اكتشف الإسلام | Discover Islam

> **تنبيه مهم قبل أي نشر عام:** المحتوى الحالي مسودة أولى. يجب أن يراجعه ماركو و/أو مختص شرعي موثوق، وأن تُعتمد الترجمات قبل إضافتها. لا تنشر التطبيق للعامة قبل هذه المراجعة.
>
> **Important:** The current content is a first draft. It must be reviewed by Marco and/or a trusted specialist, and translations must be approved before they are added. Do not publish publicly before that review.

تطبيق Flutter تعريفي بالإسلام موجّه لغير المسلمين: أسلوب هادئ يحترم عقل القارئ، لا جدال ولا ضغط، لا موسيقى إطلاقاً، لا صور للأنبياء، وكل معلومة دينية بمصدرها من القرآن الكريم (السورة ورقم الآية). المحتوى مُعدّ ومراجَع مسبقاً داخل ملفات JSON، ولا توجد إجابات ذكاء اصطناعي داخل التطبيق. يعمل دون اتصال، وبدون حسابات وبدون سيرفر.

وليس التطبيق نصوصاً فقط: الرحلات عبارة عن **تجربة فيديو داكنة مضيئة بملء الشاشة** بروح واجهات الذكر الهادئة: خلفية طبيعية ليلية متحركة مرسومة بالكود تختلف بحسب الرحلة (بحر ليلي، سماء ونجوم، واحة هادئة، أشعة نور تحت الماء) مع كرة نور تتنفس خلف النص، و**نص كبير أنيق يظهر تدريجياً كلمة كلمة** مع إبراز الكلمة الحالية بذهبي مضيء، و**قوس خرز مسبحة مضيء يمتلئ خرزة خرزة** مع التقدم وعدّاد دائري بسيط في منتصفه، ولمس الشاشة للتقدم. وفيه **تشغيل تلقائي** كالفيديو مع إيقاف مؤقت وإعادة مشهد وشريط تقدم، و**أصوات طبيعة اختيارية** (مطر خفيف ونقرة ناعمة، مولّدة محلياً، بلا موسيقى). كل الصوت موقوف افتراضياً ويُفعَّل بأزرار واضحة، وفيه زر تقليل حركة يحترم إعداد النظام أيضاً. وتوجد **تفاعلات** داخل المشاهد: اكشف البطاقة، سؤال اختيار من متعدد، وعدّاد تأملي، وهي توقف التشغيل التلقائي حتى يجيب المستخدم.

## الحالة

- اللغة: العربية أولاً (RTL). ملفا `en.json` و`ru.json` هيكل TODO فارغ بانتظار ترجمة ومراجعة، ثم تُضاف لغات أخرى بنفس الطريقة.
- الاسم «اكتشف الإسلام | Discover Islam» مقترح وغير معتمد نهائياً.
- المرحلة الخامسة (0.5.0): إلغاء قراءة النصوص صوتياً كاملة بطلب ماركو (لا خدمة ولا زر ولا حزمة)، وسلاسة وأنميشن أقوى بوضوح: انتقالات مشاهد سينمائية بتلاشٍ وانزلاق وparallax وزوم خفيف، خلفيات أغنى بطبقات متعددة السرعات وحركة كاميرا مستمرة وجسيمات نور أكثر، كلمات تنساب بظهور وارتفاع وتوهج ينتقل بلا قفز، قوس خرز يمتلئ انسيابياً مع موجة نور عند إكمال العدد، عناوين تتمدد بنابض فيزيائي حقيقي، بطاقات تنضغط بلطف وتظهر متدرجة، وانتقالات صفحات وتبويبات أنعم، مع احترام تقليل الحركة وقارئات الشاشة. التشغيل التلقائي بتوقيت طول النص فقط، وأصوات الطبيعة الاختيارية باقية موقوفة افتراضياً.
- المرحلة الرابعة (0.4.0): خمس أفكار بصرية وافق عليها ماركو، كلها مرسومة بالكود دون أصول ثنائية: حقل زهور زرقاء مضيئة تتمايل لرحلة القرآن، ساحل ليلي بصخور وأمواج وشخص ظلّي صغير لأساسيات الإسلام، تلة خضراء ليلية بنجوم وغيوم لرحلة الأخلاق، مصحف مفتوح يطفو فوق الغيوم بأشعة نور ذهبية كحركة افتتاحية عند فتح التطبيق (قابلة للتخطي باللمس وتحترم تقليل الحركة)، ونمط هندسي تتجمع شظاياه وتنفجر بنور ذهبي هادئ حول كلمة «الله» عند إكمال أي رحلة. ومعها خط «مركزي» Markazi Text الذي اختاره ماركو من نماذج مرقمة (رفض مجموعتين كاملتين قبله) ليحمل التطبيق كله: الآيات والأذكار والعناوين والشرح والأزرار والعدّادات، بأوزان 400/500/600/700. الخط مفتوح الرخصة (SIL OFL 1.1) من Google Fonts ويأتي متغير الوزن، فيُنزَّل في CI بسكربت scripts/download_fonts.sh من مستودع google/fonts الرسمي (ofl/markazitext) وتُولَّد منه أوزان ثابتة بـ fontTools إلى assets/fonts/ قبل البناء؛ ملفاته ثنائية ولا تُحفظ في المستودع، ويفشل البناء بوضوح إن تعذّر التنزيل أو التوليد. وعناوين التطبيق تتفاعل مع الضغط فتتمدد أفقياً بحركة مرنة ناعمة ثم ترتد بنابض هادئ عند الإفلات (بطاقات الرحلات والأسئلة، عنوان المشهد، نص الذكر الكبير، عناوين الشاشات)، مع اهتزاز خفيف واحترام تقليل الحركة وقارئات الشاشة، ودون تعطيل التنقل أو لمس التقدم والعدّ.
- الإصدار 0.3.0: كل ما في 0.2.0 (أيقونة وهوية ومشاهد كالفيديو) + قسم «أذكار ومسبحة» مضيء بنفس الأسلوب الليلي (6 أذكار موثقة المصدر، قوس خرز يمتلئ باللمس، عدّاد دائري، هدف 33/100/مفتوح، اهتزاز عند إكمال الجولة، وعدد اليوم محفوظ محلياً)، وحفظ تقدم محلي دون حسابات أو سيرفر (الرحلات المكتملة وآخر موضع وزر «أكمل من حيث توقفت» والمفضلة من الأسئلة)، ورحلة جديدة «محمد ﷺ: رحمة للعالمين»، فصار المجموع 6 رحلات (29 مشهداً)، 14 سؤالاً، 22 مصطلحاً. اللغات مؤجلة لما بعد الانتهاء من العربية.
- المستودع المقترح: `discover-islam` (عام). معرّف الحزمة المؤقت: `com.discoverislam.discoverIslam` (iOS) — راجعه قبل التوقيع/التوزيع، لأن شهادتك وأداة التوقيع قد تتطلب معرّفاً معيناً.

## البناء عبر GitHub Actions

عند الدفع إلى `main` أو التشغيل اليدوي، يعمل `.github/workflows/build.yml` (Flutter مثبّت على 3.24.5):

1. **iOS (macOS):** يولّد مجلدي `ios/` و`android/` بسكربت `scripts/generate_platforms.sh` (لأنهما غير مولّدين محلياً بعد) مع الأيقونة المصممة بكل مقاساتها، ثم `flutter build ios --release --no-codesign` ويجمّع `Payload/Runner.app` في ملف `discover-islam-unsigned.ipa` يُرفع كـ Artifact باسم `discover-islam-unsigned-ipa`.
2. **Android (Ubuntu):** يولّد المنصات، ثم `flutter analyze` و`flutter test`، ثم يبني APK ويُرفع كـ Artifact باسم `discover-islam-debug-apk`.

تنزيل النتائج: من صفحة المستودع على GitHub ← تبويب **Actions** ← افتح آخر تشغيل ناجح ← قسم **Artifacts** في الأسفل.

### توقيع الـ IPA

الملف الناتج **غير موقّع** عمداً. نزّله ثم وقّعه بشهادتك الموجودة على جوالك بأداة التوقيع التي تستخدمها، ثم ثبّته. لا توجد أي شهادات أو مفاتيح داخل المستودع، ويمنع `.gitignore` رفع ملفات التوقيع.

### APK: الفرق بين debug وrelease

- **Debug APK** (الحالي): موقّع بمفتاح تصحيح عام، يصلح للتجربة والتثبيت المباشر على أجهزة أندرويد، لكنه أكبر حجماً وغير مناسب للنشر في المتاجر.
- **Release APK/AAB**: للنشر الرسمي، ويحتاج مفتاح توقيع خاصاً بك (keystore) تحفظه خارج المستودع. الـ APK غير الموقّع أصلاً لا يقبل التثبيت على أندرويد، لذلك لا نبني release غير موقّع. عند الجاهزية للنشر نضيف إعداد توقيع release بمفاتيحك السرية في GitHub Secrets.

## البناء محلياً (عند توفر Flutter)

```bash
flutter pub get
bash scripts/generate_platforms.sh   # مرة واحدة إن لم توجد ios/android
flutter run
flutter analyze && flutter test
```

## المحتوى والصوت

- المحتوى: `assets/content/ar.json` (واجهة + أسئلة + رحلات بمشاهد + أذكار + مصطلحات).
- حفظ التقدم: محلي فقط عبر `shared_preferences` 2.3.3 (مثبّت الإصدار لتوافقه مع Flutter 3.24.5 وiOS 13+)، ولا يغادر أي بيان جهاز المستخدم. إضافة لغة = ملف JSON جديد بنفس البنية بعد الترجمة والمراجعة، ثم تسجيلها في الكود (انظر SPEC.md).
- الصوت: `assets/audio/*.wav` مولّدة بسكربت `scripts/generate_audio.py` بأدوات Python القياسية فقط (ضجيج مُرشّح يشبه المطر/الهواء + نقرة ناعمة)، فلا حقوق نشر عليها. إعادة توليدها: `python3 scripts/generate_audio.py`.
- الخط: «مركزي» Markazi Text لكل التطبيق (آيات وأذكار وعناوين وشرح وأزرار وعدّادات) بأوزان 400/500/600/700، SIL OFL 1.1 من Google Fonts، اختاره ماركو من نماذج مرقمة. يأتي متغير الوزن فيُنزَّل في CI بسكربت `scripts/download_fonts.sh` من مستودع `google/fonts` الرسمي (`ofl/markazitext`) وتُولَّد أوزانه الثابتة بـ fontTools (`scripts/instantiate_markazi.py`) إلى `assets/fonts/` (يعمل عبر `generate_platforms.sh` قبل `flutter pub get` والبناء)، ولا تُحفظ ملفاته الثنائية في المستودع. للبناء المحلي شغّل السكربت مرة قبل `flutter run`. وعناوين الشاشات والبطاقات والمشهد والذكر تتمدد مرناً مع الضغط (`StretchyTitle`) وتحترم تقليل الحركة.
- الأيقونة: مولّدة بسكربت `scripts/generate_icon.py` (Python قياسي فقط، بلا PIL) داخل مجلدي المنصات في CI، فلا أصول ثنائية في المستودع. معاينة محلية: `python3 scripts/generate_icon.py --preview-dir /tmp/icon-preview`.

---

## English summary

**Discover Islam** is an offline Flutter app introducing Islam to non-Muslims: calm tone, no debate or pressure, no music, no depictions of prophets, and every religious statement sourced from the Qur'an (surah and ayah). Lessons feel like a calm full-screen video: continuously animated code-drawn scenes (sky, drifting sun/crescent, eight-point-star lattice, dunes, mosque silhouette, a simple faceless figure) with slow camera movement, word-by-word kinetic typography, optional auto-play timed by text length, in-scene interactions (tap-to-reveal, multiple-choice quiz, reflective counter), and optional calm nature sounds (locally generated, off by default). Version 0.3.0 adds a glowing «Adhkar & Misbaha» section in the same dark luminous style (6 sourced adhkar, bead arc filling tap by tap, circular counter, 33/100/open targets, haptic on round completion, today's count saved locally), local-only progress saving with no accounts or server (completed journeys, last position with a continue button, favourite questions), and a new journey «Muhammad ﷺ: A Mercy to the Worlds» — 6 journeys / 29 scenes, 14 questions and 22 glossary terms in total; extra languages come after Arabic is finished.

Arabic (RTL) ships first; `en.json`/`ru.json` are empty TODO structures awaiting reviewed translations. CI (`.github/workflows/build.yml`, Flutter 3.24.5 pinned) builds an **unsigned IPA** on macOS for you to sign with your own certificate, and a **debug APK** on Ubuntu for testing. Content is a first draft and needs scholarly review before any public release.
