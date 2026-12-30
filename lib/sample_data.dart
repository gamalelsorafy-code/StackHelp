import 'data.dart';

/// Fictional content for offline walkthroughs and screenshots.
class SampleStackApi extends StackApi {
  static final sample = <Json>[
    {
      'question_id': 101,
      'title': 'How can I preserve scroll position across Flutter tabs?',
      'tags': ['flutter', 'dart', 'scroll'],
      'score': 42,
      'answer_count': 3,
      'is_answered': true,
      'creation_date': 1798500000,
      'body':
          '<p>I have a tabbed screen and want each list to retain its position when switching tabs. What pattern works well?</p>',
      'link': 'https://stackoverflow.com/questions/tagged/flutter',
    },
    {
      'question_id': 102,
      'title': 'When should I use a Dart extension method?',
      'tags': ['dart', 'flutter'],
      'score': 28,
      'answer_count': 2,
      'is_answered': true,
      'creation_date': 1798450000,
      'body':
          '<p>How do extension methods help keep common transformations readable?</p>',
      'link': 'https://stackoverflow.com/questions/tagged/dart',
    },
    {
      'question_id': 103,
      'title': 'How do I group records by date in Python?',
      'tags': ['python', 'datetime'],
      'score': 19,
      'answer_count': 1,
      'is_answered': true,
      'creation_date': 1798400000,
      'body':
          '<p>I have a list of timestamped records and want to group them by day.</p>',
      'link': 'https://stackoverflow.com/questions/tagged/python',
    },
  ];
  @override
  Future<List<Json>> fetch(String path, [Json params = const {}]) async {
    if (path == '/tags') {
      return [
        for (final entry in {
          'flutter': 135000,
          'dart': 54000,
          'python': 2200000,
          'javascript': 2100000,
          'java': 1900000
        }.entries)
          {'name': entry.key, 'count': entry.value},
      ];
    }
    final match = RegExp(r'/questions/(\d+)').firstMatch(path);
    if (match != null) {
      final id = int.parse(match.group(1)!);
      if (path.endsWith('/answers')) {
        return [
          {
            'answer_id': id + 1000,
            'question_id': id,
            'score': 24,
            'is_accepted': true,
            'body':
                '<p>Use a stable PageStorageKey for each scrollable list. Flutter can restore its offset when the tab is rebuilt.</p><pre><code>ListView(key: const PageStorageKey("feed"), children: items)</code></pre>',
          }
        ];
      }
      return sample.where((q) => q['question_id'] == id).toList();
    }
    var items = sample.toList();
    final tag = params['tagged'] as String?;
    if (tag != null && tag.isNotEmpty) {
      final tags = tag.split(';');
      items = items
          .where((q) => tags.every((t) => (q['tags'] as List).contains(t)))
          .toList();
    }
    final query = params['q'] as String?;
    if (query != null && query.isNotEmpty) {
      items = items
          .where((q) =>
              q['title'].toString().toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    return items;
  }
}
