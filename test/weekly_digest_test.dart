import 'package:flutter_test/flutter_test.dart';
import 'package:stackhelp/data.dart';

class DigestTestApi extends StackApi {
  final List<Json> requests = [];

  @override
  Future<List<Json>> fetch(String path, [Json params = const {}]) async {
    requests.add(params);
    return [
      {'question_id': 1, 'creation_date': 1000000, 'score': 5},
      {'question_id': 2, 'creation_date': 1000001, 'score': 10},
      {'question_id': 3, 'creation_date': 1, 'score': 99},
      {'question_id': 4, 'creation_date': 2000000, 'score': 99},
    ];
  }
}

void main() {
  test('weekly digest filters dates, deduplicates and ranks questions',
      () async {
    final api = DigestTestApi();
    final result = await api.weeklyDigest(
      ['dart', 'flutter', 'dart'],
      now: DateTime.fromMillisecondsSinceEpoch(1100000000),
    );
    expect(api.requests.length, 2);
    expect(result.map((q) => q['question_id']), [2, 1]);
    expect(await api.weeklyDigest([]), isEmpty);
  });
}
