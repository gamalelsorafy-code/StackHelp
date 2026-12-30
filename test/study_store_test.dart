import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stackhelp/data.dart';
import 'package:stackhelp/sample_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('local study data survives reload', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = StudyStore(prefs, false);
    await store.start();
    expect(store.followed, contains('flutter'));
    await store.finishOnboarding();
    await store.login('student@example.com', 'password',
        displayName: 'Student');
    await store.follow('python');
    await store.toggleBookmark({'question_id': 101, 'title': 'Example'});
    await store.putNote({
      'id': 'n1',
      'title': 'Example',
      'body': 'Study',
      'tags': ['flutter']
    });
    final restored = StudyStore(prefs, false);
    await restored.start();
    expect(restored.onboarded, isTrue);
    expect(restored.signedIn, isTrue);
    expect(restored.followed, isNot(contains('python')));
    expect(restored.bookmarks, hasLength(1));
    expect(restored.notes, hasLength(1));
    await restored.deleteNote('n1');
    expect(restored.notes, isEmpty);
  });
  test('sample detail and answers are linked', () async {
    final api = SampleStackApi();
    final detail = await api.detail(101);
    final answers = await api.answers(101);
    expect(detail['question_id'], 101);
    expect(answers.first['question_id'], 101);
    expect(answers.first['is_accepted'], isTrue);
  });
}
