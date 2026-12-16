import 'package:discover_islam/models/content.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses a minimal content file', () {
    final content = AppContent.fromJson(<String, dynamic>{
      'locale': 'ar',
      'status': 'draft',
      'ui': <String, dynamic>{'appName': 'اكتشف الإسلام'},
      'questions': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'who-is-allah',
          'title': 'من هو الله؟',
          'shortAnswer': 'الله واحد.',
          'body': <String>['فقرة.'],
          'verses': <Map<String, dynamic>>[
            <String, dynamic>{
              'text': 'قُلْ هُوَ اللَّهُ أَحَدٌ',
              'reference': 'سورة الإخلاص، الآية 1',
            },
          ],
          'tags': <String>['الله'],
        },
      ],
      'journeys': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'basics',
          'title': 'أساسيات الإسلام',
          'subtitle': 'مشاهد قصيرة',
          'minutes': 3,
          'scenes': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 's1',
              'visual': 'star',
              'title': 'التوحيد',
              'body': 'الله واحد.',
              'interaction': <String, dynamic>{
                'type': 'quiz',
                'prompt': 'ما معنى التوحيد؟',
                'options': <String>['الله واحد', 'آلهة كثيرة'],
                'correctIndex': 0,
              },
            },
          ],
        },
      ],
      'adhkar': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'subhanallah',
          'text': 'سبحان الله',
          'virtue': 'تنزيه الله عن كل نقص.',
          'source': 'سورة الأحزاب، الآيتان 41-42',
        },
      ],
      'glossary': <dynamic>[],
      'learnMore': <String, dynamic>{'title': 'أعرف أكثر'},
    });

    expect(content.locale, 'ar');
    expect(content.questions, hasLength(1));
    expect(content.questions.first.verses.first.reference,
        'سورة الإخلاص، الآية 1');
    expect(content.questions.first.matches(normalizeArabic('الله')), isTrue);
    expect(content.questions.first.matches(normalizeArabic('رياضة')), isFalse);
    expect(content.journeys.first.scenes.first.interaction?.type, 'quiz');
    expect(content.adhkar, hasLength(1));
    expect(content.adhkar.first.source, contains('الأحزاب'));
    expect(
      content.journeys.first.scenes.first.interaction?.correctIndex,
      0,
    );
  });


  test('tolerates a TODO language stub', () {
    final content = AppContent.fromJson(<String, dynamic>{
      'locale': 'en',
      'status': 'todo',
      'ui': <String, dynamic>{},
      'questions': <dynamic>[],
      'journeys': <dynamic>[],
      'glossary': <dynamic>[],
    });
    expect(content.questions, isEmpty);
    expect(content.learnMore.title, isNotEmpty);
  });
}
