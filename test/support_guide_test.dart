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
}
