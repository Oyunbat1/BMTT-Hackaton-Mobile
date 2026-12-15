import 'package:flutter_test/flutter_test.dart';
import 'package:sos_app/app/model/support_content.dart';
import 'package:sos_app/app/service/support_guide.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SupportContent content;

  setUpAll(() async => content = await SupportContent.load());

  test('empty text gives no result', () {
    expect(analyseText('   ', content), isNull);
  });

  test('bullying + fear: same topics and choice as the prototype', () {
    final GuideResult r = analyseText('Ангийн хүүхдүүд намайг байнга шоглож дээрэлхэж байна, айж байна', content)!;
    expect(r.topicLabels, <String>['дээрэлхэлт', 'сэтгэл түгшил']);
    expect(r.kind, RequestKind.both);
    expect(r.isEmergency, isFalse);
    expect(r.videos.first.video.id, 'vid-bullying-student');
    expect(r.psychologist?.psychologist.id, 'psy-enkhtuya');
  });

  test('wanting to talk points to the help form', () {
    final GuideResult r = analyseText('Шалгалтын стресс их байна, хэн нэгэнтэй ярилцмаар байна', content)!;
    expect(r.kind, RequestKind.help);
    expect(r.topicLabels.first, 'стресс');
  });

  test('being hurt right now is flagged as an emergency', () {
    expect(analyseText('Одоо намайг зодож байна', content)!.isEmergency, isTrue);
    expect(analyseText('Хутга барьсан хүүхэд байна', content)!.isEmergency, isTrue);
  });

  test('a negated danger phrase is not an emergency', () {
    expect(analyseText('Одоо цохиогүй ээ', content)!.isEmergency, isFalse);
  });

  test('phone numbers and e-mails are ignored', () {
    final GuideResult r = analyseText('99112233 test@mail.com', content)!;
    expect(r.topicLabels, <String>['дэмжлэг хайх']);
    expect(r.videos, isEmpty);
  });

  test('the AI reading replaces the keywords, and the phone still checks for danger', () {
    final GuideAi ai = GuideAi.fromJson(<String, dynamic>{
      'isEmergency': false,
      'kind': 'report',
      'topics': <String>['bullying_violence', 'unknown_topic'],
      'labels': <String>['цахим дээрэлхэлт'],
      'summary': 'Ойлголоо.',
    });
    // Latin script: no keyword matches, so everything below comes from the AI.
    final GuideResult r = analyseText('namaig deerelheed baina', content, ai: ai)!;
    expect(r.kind, RequestKind.report);
    expect(r.topicLabels, <String>['цахим дээрэлхэлт']);
    expect(r.summary, 'Ойлголоо.');
    expect(r.videos.first.video.id, 'vid-bullying-student');
    expect(r.isEmergency, isFalse);
    expect(analyseText('Хутга барьсан хүүхэд байна', content, ai: ai)!.isEmergency, isTrue);

    // Picks from the app's list win; ids the app does not have (or for another role) are ignored.
    final GuideResult picked = analyseText(
      'x',
      content,
      ai: GuideAi(
        isEmergency: false,
        kind: RequestKind.help,
        topics: const <String>['bullying_violence'],
        labels: const <String>[],
        summary: '',
        picks: const <String>['vid-stress-student', 'vid-made-up', 'vid-stress-teacher', 'psy-temuulen'],
      ),
    )!;
    expect(picked.videos.map((v) => v.video.id), <String>['vid-stress-student']);
    expect(picked.psychologist?.psychologist.id, 'psy-temuulen');
  });
}
