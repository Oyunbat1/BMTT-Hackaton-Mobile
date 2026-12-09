import 'package:flutter_test/flutter_test.dart';
import 'package:sos_app/app/model/opportunities.dart';
import 'package:sos_app/app/model/support_content.dart';
import 'package:sos_app/pages/attitude_quiz/logic/quiz_result.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sample opportunities load and parse', () async {
    final Opportunities o = await Opportunities.load();
    expect(o.places, hasLength(8));
    expect(o.events, hasLength(5));
    expect(o.volunteering, hasLength(4));
    expect(o.programsFor('teacher').every((Program p) => p.audienceRole != 'student'), isTrue);
    expect(o.exercisesFor('teacher').map((Exercise e) => e.id), isNot(contains('ex-grounding-54321')));
    expect(o.studentQuiz.questions, hasLength(10));
    expect(o.teacherQuiz.questions.every((QuizQuestion q) => q.options.length == 4), isTrue);
    expect(o.places.firstWhere((Place p) => p.category == 'hiking').route, isNotNull);
    // Support content still loads next to it.
    expect((await SupportContent.load()).videos, isNotEmpty);
  });

  test('quiz result counts tags and reports ties', () async {
    final QuizSet set = (await Opportunities.load()).studentQuiz;
    // Pick the "solution" option everywhere.
    final Map<int, String> all = <int, String>{
      for (final QuizQuestion q in set.questions)
        q.number: q.options.firstWhere((QuizOption o) => o.tag == 'solution').letter,
    };
    final QuizResult r = QuizResult.of(set, all);
    expect(r.counts['solution'], 10);
    expect(r.topTags, <String>['solution']);
    expect(r.example?.questionNumber, 1);

    // Five "solution" + five "reflect" is a tie.
    final Map<int, String> tie = <int, String>{
      for (final QuizQuestion q in set.questions)
        q.number: q.options.firstWhere((QuizOption o) => o.tag == (q.number <= 5 ? 'solution' : 'reflect')).letter,
    };
    expect(QuizResult.of(set, tie).topTags, <String>['solution', 'reflect']);
    expect(joinMn(<String>['a', 'b', 'c']), 'a, b болон c');
  });
}
