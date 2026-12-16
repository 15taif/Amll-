/// Data models for the bundled, pre-reviewed content.
///
/// Content lives in `assets/content/<locale>.json` (one file per language),
/// so adding a language later means adding one JSON file with the same
/// structure — no code changes to the models.
library;

class AppContent {
  const AppContent({
    required this.locale,
    required this.status,
    required this.ui,
    required this.questions,
    required this.journeys,
    required this.adhkar,
    required this.glossary,
    required this.learnMore,
  });

  factory AppContent.fromJson(Map<String, dynamic> json) {
    return AppContent(
      locale: json['locale'] as String? ?? 'ar',
      status: json['status'] as String? ?? 'draft',
      ui: UiStrings.fromJson(_asMap(json['ui'])),
      questions: _asMapList(json['questions'])
          .map(Question.fromJson)
          .toList(growable: false),
      journeys: _asMapList(json['journeys'])
          .map(Journey.fromJson)
          .toList(growable: false),
      adhkar: _asMapList(json['adhkar'])
          .map(DhikrItem.fromJson)
          .toList(growable: false),
      glossary: _asMapList(json['glossary'])
          .map(GlossaryTerm.fromJson)
          .toList(growable: false),
      learnMore: LearnMore.fromJson(_asMap(json['learnMore'])),
    );
  }

  final String locale;

  /// Editorial status of this language file, e.g. `draft` or `reviewed`.
  final String status;
  final UiStrings ui;
  final List<Question> questions;
  final List<Journey> journeys;
  final List<DhikrItem> adhkar;
  final List<GlossaryTerm> glossary;
  final LearnMore learnMore;
}

class UiStrings {
  const UiStrings({
    required this.appName,
    required this.tagline,
    required this.welcomeTitle,
    required this.welcomeBody,
    required this.navHome,
    required this.navJourneys,
    required this.navFaq,
    required this.navGlossary,
    required this.navLearnMore,
    required this.startFromQuestion,
    required this.shortJourneys,
    required this.searchHint,
    required this.noResults,
    required this.sources,
    required this.minutesRead,
    required this.languagesNote,
    required this.loadingError,
    required this.next,
    required this.previous,
    required this.finish,
    required this.tapToReveal,
    required this.soundOn,
    required this.soundOff,
    required this.playLesson,
    required this.pauseLesson,
    required this.replayScene,
    required this.motionOn,
    required this.motionOff,
    required this.showFullText,
    required this.navAdhkar,
    required this.adhkarTitle,
    required this.adhkarSubtitle,
    required this.adhkarNote,
    required this.tapToCount,
    required this.chooseDhikr,
    required this.resetCount,
    required this.targetLabel,
    required this.openEnded,
    required this.todayCount,
    required this.roundsLabel,
    required this.continueJourney,
    required this.completedLabel,
    required this.yourProgress,
    required this.sceneOf,
    required this.favouriteLabel,
    required this.addFavourite,
    required this.removeFavourite,
    required this.appearanceTitle,
    required this.appearanceSubtitle,
    required this.appearancePhase,
    required this.appearanceDawn,
    required this.appearanceNight,
    required this.appearanceSoftness,
    required this.appearanceWarmth,
    required this.appearanceCool,
    required this.appearanceWarm,
    required this.appearanceAuto,
    required this.appearanceAutoNote,
    required this.appearanceNote,
    required this.backLabel,
  });

  factory UiStrings.fromJson(Map<String, dynamic> json) {
    String pick(String key, String fallback) =>
        json[key] as String? ?? fallback;
    return UiStrings(
      appName: pick('appName', 'اكتشف الإسلام'),
      tagline: pick('tagline', 'Discover Islam'),
      welcomeTitle: pick('welcomeTitle', 'أهلاً بك'),
      welcomeBody: pick('welcomeBody', ''),
      navHome: pick('navHome', 'الرئيسية'),
      navJourneys: pick('navJourneys', 'رحلات'),
      navFaq: pick('navFaq', 'أسئلة'),
      navGlossary: pick('navGlossary', 'مصطلحات'),
      navLearnMore: pick('navLearnMore', 'أعرف أكثر'),
      startFromQuestion: pick('startFromQuestion', 'ابدأ من سؤالك'),
      shortJourneys: pick('shortJourneys', 'رحلات قصيرة'),
      searchHint: pick('searchHint', 'ابحث في الأسئلة…'),
      noResults: pick('noResults', 'لا توجد نتائج مطابقة. جرّب كلمة أخرى.'),
      sources: pick('sources', 'من القرآن الكريم'),
      minutesRead: pick('minutesRead', 'دقائق قراءة'),
      languagesNote: pick('languagesNote', ''),
      loadingError: pick(
        'loadingError',
        'تعذّر تحميل المحتوى. أعد فتح التطبيق وحاول مرة أخرى.',
      ),
      next: pick('next', 'التالي'),
      previous: pick('previous', 'السابق'),
      finish: pick('finish', 'إنهاء'),
      tapToReveal: pick('tapToReveal', 'المس البطاقة لتكشف الإجابة'),
      soundOn: pick('soundOn', 'تشغيل الصوت الهادئ'),
      soundOff: pick('soundOff', 'كتم الصوت'),
      playLesson: pick('playLesson', 'تشغيل الدرس كفيديو'),
      pauseLesson: pick('pauseLesson', 'إيقاف مؤقت'),
      replayScene: pick('replayScene', 'إعادة المشهد'),
      motionOn: pick('motionOn', 'تشغيل الحركة'),
      motionOff: pick('motionOff', 'تقليل الحركة'),
      showFullText: pick('showFullText', 'إظهار النص كاملاً'),
      navAdhkar: pick('navAdhkar', 'أذكار'),
      adhkarTitle: pick('adhkarTitle', 'أذكار ومسبحة'),
      adhkarSubtitle: pick('adhkarSubtitle', 'اذكر الله بهدوء، خرزة خرزة'),
      adhkarNote: pick('adhkarNote', ''),
      tapToCount: pick('tapToCount', 'المس الشاشة للعدّ'),
      chooseDhikr: pick('chooseDhikr', 'اختر الذكر'),
      resetCount: pick('resetCount', 'تصفير'),
      targetLabel: pick('targetLabel', 'العدد'),
      openEnded: pick('openEnded', 'مفتوح'),
      todayCount: pick('todayCount', 'عدد اليوم'),
      roundsLabel: pick('roundsLabel', 'جولات'),
      continueJourney: pick('continueJourney', 'أكمل من حيث توقفت'),
      completedLabel: pick('completedLabel', 'مكتملة ✓'),
      yourProgress: pick('yourProgress', 'تقدمك'),
      sceneOf: pick('sceneOf', 'المشهد'),
      favouriteLabel: pick('favouriteLabel', 'المفضلة'),
      addFavourite: pick('addFavourite', 'أضف إلى المفضلة'),
      removeFavourite: pick('removeFavourite', 'أزل من المفضلة'),
      appearanceTitle: pick('appearanceTitle', 'المظهر'),
      appearanceSubtitle: pick(
        'appearanceSubtitle',
        'فجر وغروب وليل، بنعومة ودفء على ذوقك',
      ),
      appearancePhase: pick('appearancePhase', 'وقت المشهد'),
      appearanceDawn: pick('appearanceDawn', 'فجر'),
      appearanceNight: pick('appearanceNight', 'ليل'),
      appearanceSoftness: pick('appearanceSoftness', 'النعومة'),
      appearanceWarmth: pick('appearanceWarmth', 'الدفء'),
      appearanceCool: pick('appearanceCool', 'بارد'),
      appearanceWarm: pick('appearanceWarm', 'دافئ'),
      appearanceAuto: pick('appearanceAuto', 'تلقائي حسب وقت الجهاز'),
      appearanceAutoNote: pick(
        'appearanceAutoNote',
        'يتبع المشهد وقت جهازك من الفجر إلى الليل',
      ),
      appearanceNote: pick(
        'appearanceNote',
        'يؤثر المظهر في ألوان التطبيق وخلفيات المشاهد والزجاج، ويُحفظ على جهازك فقط.',
      ),
      backLabel: pick('backLabel', 'رجوع'),
    );
  }

  final String appName;
  final String tagline;
  final String welcomeTitle;
  final String welcomeBody;
  final String navHome;
  final String navJourneys;
  final String navFaq;
  final String navGlossary;
  final String navLearnMore;
  final String startFromQuestion;
  final String shortJourneys;
  final String searchHint;
  final String noResults;
  final String sources;
  final String minutesRead;
  final String languagesNote;
  final String loadingError;
  final String next;
  final String previous;
  final String finish;
  final String tapToReveal;
  final String soundOn;
  final String soundOff;
  final String playLesson;
  final String pauseLesson;
  final String replayScene;
  final String motionOn;
  final String motionOff;
  final String showFullText;
  final String navAdhkar;
  final String adhkarTitle;
  final String adhkarSubtitle;
  final String adhkarNote;
  final String tapToCount;
  final String chooseDhikr;
  final String resetCount;
  final String targetLabel;
  final String openEnded;
  final String todayCount;
  final String roundsLabel;
  final String continueJourney;
  final String completedLabel;
  final String yourProgress;
  final String sceneOf;
  final String favouriteLabel;
  final String addFavourite;
  final String removeFavourite;
  final String appearanceTitle;
  final String appearanceSubtitle;
  final String appearancePhase;
  final String appearanceDawn;
  final String appearanceNight;
  final String appearanceSoftness;
  final String appearanceWarmth;
  final String appearanceCool;
  final String appearanceWarm;
  final String appearanceAuto;
  final String appearanceAutoNote;
  final String appearanceNote;
  final String backLabel;
}

class Verse {
  const Verse({required this.text, required this.reference});

  factory Verse.fromJson(Map<String, dynamic> json) {
    return Verse(
      text: json['text'] as String? ?? '',
      reference: json['reference'] as String? ?? '',
    );
  }

  /// Exact Qur'anic wording (may be an excerpt, marked with … in content).
  final String text;

  /// Surah name and ayah number, e.g. «سورة البقرة، الآية 256».
  final String reference;
}

class Question {
  const Question({
    required this.id,
    required this.title,
    required this.shortAnswer,
    required this.body,
    required this.verses,
    required this.tags,
    required this.visual,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      shortAnswer: json['shortAnswer'] as String? ?? '',
      body: _asStringList(json['body']),
      verses: _asMapList(json['verses'])
          .map(Verse.fromJson)
          .toList(growable: false),
      tags: _asStringList(json['tags']),
      visual: json['visual'] as String? ?? 'star',
    );
  }

  final String id;
  final String title;
  final String shortAnswer;
  final List<String> body;
  final List<Verse> verses;
  final List<String> tags;

  /// Key for the animated visual header, e.g. `star`, `arch`, `waves`.
  final String visual;

  bool matches(String normalizedQuery) {
    if (normalizedQuery.isEmpty) return true;
    final haystack = normalizeArabic(
      [title, shortAnswer, ...body, ...tags].join(' '),
    );
    return haystack.contains(normalizedQuery);
  }
}

class Journey {
  const Journey({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.minutes,
    required this.scenes,
  });

  factory Journey.fromJson(Map<String, dynamic> json) {
    return Journey(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      minutes: json['minutes'] as int? ?? 3,
      scenes: _asMapList(json['scenes'])
          .map(LessonScene.fromJson)
          .toList(growable: false),
    );
  }

  final String id;
  final String title;
  final String subtitle;
  final int minutes;

  /// A journey is a sequence of short animated scenes, not long paragraphs.
  final List<LessonScene> scenes;
}

/// One scene in the animated lesson player.
class LessonScene {
  const LessonScene({
    required this.id,
    required this.visual,
    required this.title,
    required this.body,
    this.verse,
    this.interaction,
  });

  factory LessonScene.fromJson(Map<String, dynamic> json) {
    final verseJson = json['verse'];
    final interactionJson = json['interaction'];
    return LessonScene(
      id: json['id'] as String? ?? '',
      visual: json['visual'] as String? ?? 'star',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      verse: verseJson is Map<String, dynamic>
          ? Verse.fromJson(verseJson)
          : null,
      interaction: interactionJson is Map<String, dynamic>
          ? Interaction.fromJson(interactionJson)
          : null,
    );
  }

  final String id;

  /// Animated visual key: star, arch, waves, sun, moon, book, heart, hands,
  /// balance. Rendered by AnimatedVisual with CustomPainter; no image assets.
  final String visual;
  final String title;
  final String body;
  final Verse? verse;
  final Interaction? interaction;
}

/// A small in-scene interaction. Supported [type] values in v1:
/// `reveal` (tap to reveal), `quiz` (multiple choice), `counter` (tap count).
class Interaction {
  const Interaction({
    required this.type,
    required this.prompt,
    this.revealText = '',
    this.options = const <String>[],
    this.correctIndex = -1,
    this.feedbackCorrect = '',
    this.feedbackWrong = '',
    this.target = 0,
    this.doneText = '',
  });

  factory Interaction.fromJson(Map<String, dynamic> json) {
    return Interaction(
      type: json['type'] as String? ?? 'reveal',
      prompt: json['prompt'] as String? ?? '',
      revealText: json['revealText'] as String? ?? '',
      options: _asStringList(json['options']),
      correctIndex: json['correctIndex'] as int? ?? -1,
      feedbackCorrect: json['feedbackCorrect'] as String? ?? '',
      feedbackWrong: json['feedbackWrong'] as String? ?? '',
      target: json['target'] as int? ?? 0,
      doneText: json['doneText'] as String? ?? '',
    );
  }

  final String type;
  final String prompt;
  final String revealText;
  final List<String> options;
  final int correctIndex;
  final String feedbackCorrect;
  final String feedbackWrong;
  final int target;
  final String doneText;
}

/// One remembrance (dhikr) in the glowing misbaha section. [virtue] is a
/// short, sourced note and [source] its reference (Qur'an surah/ayah or a
/// well-known hadith collection) — never an invented text or grading.
class DhikrItem {
  const DhikrItem({
    required this.id,
    required this.text,
    required this.virtue,
    required this.source,
  });

  factory DhikrItem.fromJson(Map<String, dynamic> json) {
    return DhikrItem(
      id: json['id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      virtue: json['virtue'] as String? ?? '',
      source: json['source'] as String? ?? '',
    );
  }

  final String id;
  final String text;
  final String virtue;
  final String source;
}

class GlossaryTerm {
  const GlossaryTerm({
    required this.term,
    required this.transliteration,
    required this.definition,
  });

  factory GlossaryTerm.fromJson(Map<String, dynamic> json) {
    return GlossaryTerm(
      term: json['term'] as String? ?? '',
      transliteration: json['transliteration'] as String? ?? '',
      definition: json['definition'] as String? ?? '',
    );
  }

  final String term;
  final String transliteration;
  final String definition;
}

class LearnMore {
  const LearnMore({
    required this.title,
    required this.body,
    required this.suggestions,
    required this.note,
  });

  factory LearnMore.fromJson(Map<String, dynamic> json) {
    return LearnMore(
      title: json['title'] as String? ?? 'أريد أن أعرف أكثر',
      body: _asStringList(json['body']),
      suggestions: _asStringList(json['suggestions']),
      note: json['note'] as String? ?? '',
    );
  }

  final String title;
  final List<String> body;
  final List<String> suggestions;
  final String note;
}

/// Light Arabic normalization so search matches with or without diacritics
/// and common letter variants (إ/أ/آ → ا، ة → ه، ى → ي).
String normalizeArabic(String input) {
  var result = input.toLowerCase();
  result = result.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');
  result = result
      .replaceAll(RegExp(r'[إأآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي');
  return result;
}

Map<String, dynamic> _asMap(dynamic value) =>
    value is Map<String, dynamic> ? value : const <String, dynamic>{};

List<Map<String, dynamic>> _asMapList(dynamic value) {
  if (value is! List) return const [];
  return value.whereType<Map<String, dynamic>>().toList(growable: false);
}

List<String> _asStringList(dynamic value) {
  if (value is! List) return const [];
  return value.whereType<String>().toList(growable: false);
}
