import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';

import 'data.dart';
import 'sample_data.dart';

final StackApi api =
    const bool.fromEnvironment('DEMO_CONTENT') ? SampleStackApi() : StackApi();
const ink = Color(0xff153b38);
const accent = Color(0xff126e69);

void message(BuildContext context, Object error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
  );
}

Future<void> guarded(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
  } catch (e) {
    if (context.mounted) message(context, e);
  }
}

class OnboardingScreen extends StatefulWidget {
  final StudyStore store;
  const OnboardingScreen({super.key, required this.store});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int page = 0;
  final titles = [
    'Learn from real questions',
    'Follow your tags',
    'Keep smart notes',
  ];
  final descriptions = [
    'Explore programming questions and learn from community answers.',
    'Build a feed around the languages and tools you study.',
    'Save useful answers and connect your notes to the questions that inspired them.',
  ];
  final icons = [
    Icons.forum_rounded,
    Icons.sell_rounded,
    Icons.edit_note_rounded,
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.layers_rounded, color: accent),
                    const SizedBox(width: 8),
                    const Text(
                      'StackHelp',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: widget.store.finishOnboarding,
                      child: const Text('Skip'),
                    ),
                  ],
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Container(
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              color: const Color(0xffd8ebe5),
                              borderRadius: BorderRadius.circular(48),
                            ),
                            child: Icon(icons[page], size: 84, color: accent),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            titles[page],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: ink,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            descriptions[page],
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 17, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    3,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.all(4),
                      width: i == page ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == page ? accent : Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      if (page == 2) {
                        widget.store.finishOnboarding();
                      } else {
                        setState(() => page++);
                      }
                    },
                    child: Text(page == 2 ? 'Get started' : 'Next'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class AuthScreen extends StatefulWidget {
  final StudyStore store;
  const AuthScreen({super.key, required this.store});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool signup = false;
  bool busy = false;
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();
  final form = GlobalKey<FormState>();
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    super.dispose();
  }

  Future<void> submit(Future<void> Function() action) async {
    setState(() => busy = true);
    await guarded(context, action);
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.layers_rounded, color: accent, size: 56),
                      const SizedBox(height: 16),
                      Text(
                        signup ? 'Create your account' : 'Welcome back',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 30,
                          color: ink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.store.cloud
                            ? 'Your study space awaits.'
                            : 'Local demo mode · Firebase is not configured',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      if (signup) ...[
                        TextFormField(
                          controller: name,
                          decoration: const InputDecoration(labelText: 'Name'),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Enter your name'
                              : null,
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: (v) => v == null || !v.contains('@')
                            ? 'Enter a valid email'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: password,
                        obscureText: true,
                        decoration:
                            const InputDecoration(labelText: 'Password'),
                        validator: (v) => v == null || v.length < 6
                            ? 'Use at least 6 characters'
                            : null,
                      ),
                      if (!signup)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: busy
                                ? null
                                : () {
                                    if (!email.text.contains('@')) {
                                      message(
                                          context, 'Enter your email first.');
                                      return;
                                    }
                                    submit(() async {
                                      await widget.store.resetPassword(
                                        email.text.trim(),
                                      );
                                      if (context.mounted)
                                        message(
                                          context,
                                          'Password reset email sent.',
                                        );
                                    });
                                  },
                            child: const Text('Forgot password?'),
                          ),
                        ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: busy
                            ? null
                            : () {
                                if (form.currentState!.validate())
                                  submit(
                                    () => widget.store.login(
                                      email.text.trim(),
                                      password.text,
                                      displayName:
                                          signup ? name.text.trim() : null,
                                    ),
                                  );
                              },
                        child: Text(
                          busy
                              ? 'Please wait…'
                              : signup
                                  ? 'Sign up'
                                  : 'Log in',
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: busy
                            ? null
                            : () => submit(widget.store.googleLogin),
                        icon: const Icon(Icons.account_circle_outlined),
                        label: const Text('Continue with Google'),
                      ),
                      TextButton(
                        onPressed: busy
                            ? null
                            : () => setState(() => signup = !signup),
                        child: Text(
                          signup
                              ? 'Already have an account? Log in'
                              : 'New here? Create an account',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class MainShell extends StatefulWidget {
  final StudyStore store;
  const MainShell({super.key, required this.store});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final pages = [
      FeedScreen(store: store),
      TagsScreen(store: store),
      BookmarksScreen(store: store),
      NotesScreen(store: store),
      ProfileScreen(store: store),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: index, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.sell_outlined),
            selectedIcon: Icon(Icons.sell),
            label: 'Tags',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
          NavigationDestination(icon: Icon(Icons.edit_note), label: 'Notes'),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class PageTitle extends StatelessWidget {
  final String eyebrow, title;
  final Widget? action;
  const PageTitle(this.eyebrow, this.title, {super.key, this.action});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    eyebrow.toUpperCase(),
                    style: const TextStyle(
                      color: accent,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    title,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            if (action != null) action!,
          ],
        ),
      );
}

class AsyncList extends StatelessWidget {
  final Future<List<Json>> future;
  final Widget Function(Json) item;
  final VoidCallback retry;
  const AsyncList({
    super.key,
    required this.future,
    required this.item,
    required this.retry,
  });
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Json>>(
        future: future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (snap.hasError)
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_outlined, size: 40),
                    const Text('Could not load Stack Exchange.'),
                    TextButton(
                        onPressed: retry, child: const Text('Try again')),
                  ],
                ),
              ),
            );
          final items = snap.data ?? [];
          if (items.isEmpty)
            return const Center(child: Text('Nothing here yet.'));
          return RefreshIndicator(
            onRefresh: () async {
              retry();
            },
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              itemCount: items.length,
              itemBuilder: (_, i) => item(items[i]),
            ),
          );
        },
      );
}

String age(dynamic seconds) => seconds is num
    ? timeago.format(
        DateTime.fromMillisecondsSinceEpoch(seconds.toInt() * 1000),
      )
    : '';
String clean(dynamic value) => (value ?? '')
    .toString()
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&');

Widget discussionBody(String html, double scale) => HtmlWidget(
      html,
      textStyle: TextStyle(fontSize: 16 * scale),
      customWidgetBuilder: (element) {
        if (element.localName != 'pre') return null;
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xffe4ece8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SelectableText(element.text,
                style:
                    TextStyle(fontFamily: 'monospace', fontSize: 14 * scale)),
          ),
        );
      },
    );

class TagPill extends StatelessWidget {
  final String tag;
  const TagPill(this.tag, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xffdcece7),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          tag,
          style: const TextStyle(
            fontSize: 12,
            color: ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}

class QuestionCard extends StatelessWidget {
  final Json question;
  final StudyStore store;
  const QuestionCard(this.question, this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final tags = List<String>.from(question['tags'] ?? []);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => openQuestion(context, question, store),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                clean(question['title']),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: ink,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: tags.take(4).map((t) => TagPill(t)).toList(),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(
                    Icons.arrow_upward,
                    size: 16,
                    color: Colors.grey.shade700,
                  ),
                  Text(' ${question['score'] ?? 0}  '),
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 16,
                    color: Colors.grey.shade700,
                  ),
                  Text(' ${question['answer_count'] ?? 0}  '),
                  if (question['is_answered'] == true ||
                      question['accepted_answer_id'] != null)
                    const Icon(Icons.check_circle, size: 17, color: accent),
                  const Spacer(),
                  Text(
                    age(question['creation_date']),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void openQuestion(BuildContext context, Json q, StudyStore store) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => QuestionScreen(question: q, store: store),
    ),
  );
}

class FeedScreen extends StatefulWidget {
  final StudyStore store;
  const FeedScreen({super.key, required this.store});
  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  late Future<List<Json>> future;
  String? selected;
  String signature = '';
  @override
  void initState() {
    super.initState();
    reload();
  }

  void reload() {
    signature = widget.store.followed.join(',');
    if (selected != null && !widget.store.followed.contains(selected))
      selected = null;
    future = widget.store.followed.isEmpty
        ? Future.value([])
        : selected == null
            ? api.followedFeed(widget.store.followed)
            : api.questions(tag: selected);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: widget.store,
        builder: (context, _) {
          if (signature != widget.store.followed.join(',')) reload();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageTitle(
                'Your workspace',
                'Hot questions',
                action: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Weekly digest',
                      icon: const Icon(Icons.calendar_view_week_outlined),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              WeeklyDigestScreen(store: widget.store),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Search',
                      icon: const Icon(Icons.search),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SearchScreen(store: widget.store),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (const bool.fromEnvironment('DEMO_CONTENT'))
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text('Sample content · visual walkthrough',
                      style: TextStyle(color: accent, fontSize: 12)),
                ),
              if (widget.store.followed.isNotEmpty)
                SizedBox(
                  height: 48,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    children: [null, ...widget.store.followed]
                        .map(
                          (tag) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(tag ?? 'All tags'),
                              selected: selected == tag,
                              onSelected: (_) {
                                setState(() {
                                  selected = tag;
                                  reload();
                                });
                              },
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              Expanded(
                child: widget.store.followed.isEmpty
                    ? const Center(
                        child: Text('Follow a tag to build your feed.'))
                    : AsyncList(
                        future: future,
                        retry: () => setState(reload),
                        item: (q) => QuestionCard(q, widget.store),
                      ),
              ),
            ],
          );
        },
      );
}

class WeeklyDigestScreen extends StatefulWidget {
  final StudyStore store;
  const WeeklyDigestScreen({super.key, required this.store});

  @override
  State<WeeklyDigestScreen> createState() => _WeeklyDigestScreenState();
}

class _WeeklyDigestScreenState extends State<WeeklyDigestScreen> {
  late Future<List<Json>> future;

  @override
  void initState() {
    super.initState();
    reload();
  }

  void reload() {
    future = api.weeklyDigest(widget.store.followed);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Weekly digest')),
        body: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                  'Top questions from your followed tags in the past 7 days.'),
            ),
            Expanded(
              child: AsyncList(
                future: future,
                retry: () => setState(reload),
                item: (q) => QuestionCard(q, widget.store),
              ),
            ),
          ],
        ),
      );
}

class TagsScreen extends StatefulWidget {
  final StudyStore store;
  const TagsScreen({super.key, required this.store});
  @override
  State<TagsScreen> createState() => _TagsScreenState();
}

class _TagsScreenState extends State<TagsScreen> {
  late Future<List<Json>> future;
  @override
  void initState() {
    super.initState();
    future = api.tags();
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const PageTitle('Explore', 'Popular tags'),
          Expanded(
            child: AsyncList(
              future: future,
              retry: () => setState(() => future = api.tags()),
              item: (tag) {
                final name = tag['name'] as String;
                return AnimatedBuilder(
                  animation: widget.store,
                  builder: (context, _) => Card(
                    color: Colors.white,
                    elevation: 0,
                    child: ListTile(
                      title: Text(
                        name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: ink,
                        ),
                      ),
                      subtitle: Text('${tag['count']} questions'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TagQuestionsScreen(
                              tag: name, store: widget.store),
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: widget.store.followed.contains(name)
                            ? 'Unfollow'
                            : 'Follow',
                        icon: Icon(
                          widget.store.followed.contains(name)
                              ? Icons.check_circle
                              : Icons.add_circle_outline,
                          color: accent,
                        ),
                        onPressed: () =>
                            guarded(context, () => widget.store.follow(name)),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
}

class TagQuestionsScreen extends StatefulWidget {
  final String tag;
  final StudyStore store;
  const TagQuestionsScreen({super.key, required this.tag, required this.store});
  @override
  State<TagQuestionsScreen> createState() => _TagQuestionsScreenState();
}

class _TagQuestionsScreenState extends State<TagQuestionsScreen> {
  int tab = 0;
  late Future<List<Json>> future;
  void reload() => future = api.questions(
        tag: widget.tag,
        sort: ['creation', 'votes', 'activity'][tab],
        unanswered: tab == 2,
      );
  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(widget.tag),
          actions: [
            AnimatedBuilder(
              animation: widget.store,
              builder: (_, __) => TextButton(
                onPressed: () =>
                    guarded(context, () => widget.store.follow(widget.tag)),
                child: Text(
                  widget.store.followed.contains(widget.tag)
                      ? 'Following'
                      : 'Follow',
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Newest')),
                ButtonSegment(value: 1, label: Text('Votes')),
                ButtonSegment(value: 2, label: Text('Unanswered')),
              ],
              selected: {tab},
              onSelectionChanged: (s) => setState(() {
                tab = s.first;
                reload();
              }),
            ),
            Expanded(
              child: AsyncList(
                future: future,
                retry: () => setState(reload),
                item: (q) => QuestionCard(q, widget.store),
              ),
            ),
          ],
        ),
      );
}

class SearchScreen extends StatefulWidget {
  final StudyStore store;
  const SearchScreen({super.key, required this.store});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final query = TextEditingController();
  final tag = TextEditingController();
  bool accepted = false;
  Future<List<Json>>? future;
  @override
  void dispose() {
    query.dispose();
    tag.dispose();
    super.dispose();
  }

  void search() => setState(
        () => future = api.questions(
          query: query.text.trim(),
          tag: tag.text.trim(),
          sort: 'relevance',
          accepted: accepted,
        ),
      );
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Advanced search')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: query,
                    decoration: const InputDecoration(
                      labelText: 'Search questions',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onSubmitted: (_) => search(),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: tag,
                    decoration:
                        const InputDecoration(labelText: 'Tag (optional)'),
                    onSubmitted: (_) => search(),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Accepted answer only'),
                    value: accepted,
                    onChanged: (v) => setState(() => accepted = v),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: search,
                      child: const Text('Search'),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: future == null
                  ? const Center(
                      child: Text('Enter a query to search Stack Overflow.'),
                    )
                  : AsyncList(
                      future: future!,
                      retry: search,
                      item: (q) => QuestionCard(q, widget.store),
                    ),
            ),
          ],
        ),
      );
}

class QuestionScreen extends StatefulWidget {
  final Json question;
  final StudyStore store;
  const QuestionScreen({
    super.key,
    required this.question,
    required this.store,
  });
  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  late Future<List<dynamic>> future;
  int get id => widget.question['question_id'] as int;
  void reload() =>
      future = Future.wait<dynamic>([api.detail(id), api.answers(id)]);
  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Question'),
          actions: [
            IconButton(
              tooltip: 'Write a note',
              icon: const Icon(Icons.edit_note),
              onPressed: () =>
                  editNote(context, widget.store, question: widget.question),
            ),
            AnimatedBuilder(
              animation: widget.store,
              builder: (_, __) => IconButton(
                tooltip: 'Toggle bookmark',
                icon: Icon(
                  widget.store.saved(widget.question)
                      ? Icons.bookmark
                      : Icons.bookmark_border,
                ),
                onPressed: () => guarded(
                  context,
                  () => widget.store.toggleBookmark(widget.question),
                ),
              ),
            ),
          ],
        ),
        body: FutureBuilder<List<dynamic>>(
          future: future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting)
              return const Center(child: CircularProgressIndicator());
            if (snap.hasError)
              return Center(
                child: TextButton(
                  onPressed: () => setState(reload),
                  child: const Text('Retry loading question'),
                ),
              );
            final q = snap.data![0] as Json;
            final answers = snap.data![1] as List<Json>;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  clean(q['title']),
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: List<String>.from(q['tags'] ?? [])
                      .map((t) => TagPill(t))
                      .toList(),
                ),
                const SizedBox(height: 12),
                Text('${q['score']} votes · ${age(q['creation_date'])}'),
                Text(
                    "Asked by ${clean((q['owner'] as Map?)?['display_name'] ?? 'Community member')} · Stack Overflow"),
                discussionBody(
                    q['body'] as String? ?? '', widget.store.textScale),
                TextButton.icon(
                  onPressed: () async {
                    final url = Uri.tryParse(q['link'] as String? ?? '');
                    if (url != null && url.scheme == 'https')
                      await launchUrl(url,
                          mode: LaunchMode.externalApplication);
                  },
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('View on Stack Overflow'),
                ),
                const Divider(height: 32),
                Text(
                  'Answers · ${answers.length}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: ink,
                  ),
                ),
                ...answers.map((a) {
                  final savedItem = <String, dynamic>{
                    ...a,
                    'title': q['title'],
                    'question_id': id,
                  };
                  return Card(
                    margin: const EdgeInsets.only(top: 12),
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (a['is_accepted'] == true) ...[
                                const Icon(Icons.check_circle, color: accent),
                                const SizedBox(width: 6),
                              ],
                              Text('${a['score']} votes'),
                              const Spacer(),
                              AnimatedBuilder(
                                animation: widget.store,
                                builder: (_, __) => IconButton(
                                  tooltip: 'Save answer',
                                  icon: Icon(
                                    widget.store.saved(savedItem)
                                        ? Icons.bookmark
                                        : Icons.bookmark_border,
                                  ),
                                  onPressed: () => guarded(
                                    context,
                                    () =>
                                        widget.store.toggleBookmark(savedItem),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          discussionBody(a['body'] as String? ?? '',
                              widget.store.textScale),
                          Text(
                              "Answered by ${clean((a['owner'] as Map?)?['display_name'] ?? 'Community member')}"),
                          TextButton(
                            onPressed: () => launchUrl(
                              Uri.parse(
                                  'https://stackoverflow.com/a/${a['answer_id']}'),
                              mode: LaunchMode.externalApplication,
                            ),
                            child: const Text('View original answer'),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            );
          },
        ),
      );
}

class BookmarksScreen extends StatelessWidget {
  final StudyStore store;
  const BookmarksScreen({super.key, required this.store});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: store,
        builder: (_, __) => Column(
          children: [
            const PageTitle('Your library', 'Bookmarks'),
            Expanded(
              child: store.bookmarks.isEmpty
                  ? const Center(
                      child: Text('Save a question or answer to find it here.'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: store.bookmarks.length,
                      itemBuilder: (context, i) {
                        final item = store.bookmarks[i];
                        return Card(
                          color: Colors.white,
                          child: ListTile(
                            leading: Icon(
                              item['answer_id'] != null
                                  ? Icons.chat_bubble_outline
                                  : Icons.help_outline,
                              color: accent,
                            ),
                            title: Text(clean(item['title'])),
                            subtitle: Text(
                              item['answer_id'] != null
                                  ? 'Saved answer'
                                  : 'Saved question',
                            ),
                            onTap: () => openQuestion(context, item, store),
                            trailing: IconButton(
                              tooltip: 'Remove bookmark',
                              icon: const Icon(Icons.bookmark, color: accent),
                              onPressed: () => guarded(
                                context,
                                () => store.toggleBookmark(item),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      );
}

void editNote(
  BuildContext context,
  StudyStore store, {
  Json? question,
  Json? note,
}) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => NoteEditor(store: store, question: question, note: note),
    ),
  );
}

class NotesScreen extends StatelessWidget {
  final StudyStore store;
  const NotesScreen({super.key, required this.store});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: store,
        builder: (_, __) => Column(
          children: [
            PageTitle(
              'Study notebook',
              'Notes',
              action: IconButton(
                tooltip: 'New note',
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => editNote(context, store),
              ),
            ),
            Expanded(
              child: store.notes.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Your study notes will appear here.'),
                          TextButton(
                            onPressed: () => editNote(context, store),
                            child: const Text('Write a note'),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: store.notes.length,
                      itemBuilder: (context, i) {
                        final note = store.notes[i];
                        return Card(
                          color: Colors.white,
                          child: ListTile(
                            title: Text(
                              note['title'] as String? ?? 'Note',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              note['body'] as String? ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => editNote(context, store, note: note),
                            trailing: const Icon(Icons.chevron_right),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      );
}

class NoteEditor extends StatefulWidget {
  final StudyStore store;
  final Json? question, note;
  const NoteEditor({super.key, required this.store, this.question, this.note});
  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  late final TextEditingController title, body, tags;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    title = TextEditingController(
      text: widget.note?['title'] ?? clean(widget.question?['title']),
    );
    body = TextEditingController(text: widget.note?['body'] ?? '');
    tags = TextEditingController(
      text: (widget.note?['tags'] as List? ??
              widget.question?['tags'] as List? ??
              [])
          .join(', '),
    );
  }

  @override
  void dispose() {
    title.dispose();
    body.dispose();
    tags.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (title.text.trim().isEmpty || body.text.trim().isEmpty) {
      message(context, 'Enter a title and note.');
      return;
    }
    setState(() => busy = true);
    await guarded(context, () async {
      await widget.store.putNote({
        'id': widget.note?['id'] ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        'title': title.text.trim(),
        'body': body.text.trim(),
        'tags': tags.text
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
        'questionId':
            widget.note?['questionId'] ?? widget.question?['question_id'],
        'questionTitle':
            widget.note?['questionTitle'] ?? widget.question?['title'],
        'updatedAt': DateTime.now().toIso8601String(),
      });
      if (mounted) Navigator.of(context).pop();
    });
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final questionId =
        widget.note?['questionId'] ?? widget.question?['question_id'];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Note editor'),
        actions: [
          TextButton(onPressed: busy ? null : save, child: const Text('Save')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (questionId != null) ...[
            Card(
              color: const Color(0xffdcece7),
              child: ListTile(
                leading: const Icon(Icons.link, color: accent),
                title: Text(
                  clean(
                    widget.note?['questionTitle'] ?? widget.question?['title'],
                  ),
                ),
                onTap: () => openQuestion(
                    context,
                    {
                      'question_id': questionId,
                    },
                    widget.store),
              ),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: title,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: tags,
            decoration: const InputDecoration(
              labelText: 'Tags',
              hintText: 'flutter, state',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: body,
            minLines: 10,
            maxLines: 20,
            decoration: const InputDecoration(
              labelText: 'Study note',
              alignLabelWithHint: true,
            ),
          ),
          if (widget.note != null)
            TextButton(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text('Delete this note?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirm != true || !context.mounted) return;
                await guarded(context, () async {
                  await widget.store.deleteNote(widget.note!['id'] as String);
                  if (context.mounted) Navigator.pop(context);
                });
              },
              child: const Text('Delete note'),
            ),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  final StudyStore store;
  const ProfileScreen({super.key, required this.store});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: store,
        builder: (_, __) => Column(
          children: [
            const PageTitle('Account', 'Profile & settings'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: accent,
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                      title: Text(
                        store.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(store.email),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Followed tags',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: ink,
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    children: store.followed
                        .map(
                          (tag) => InputChip(
                            label: Text(tag),
                            onDeleted: () =>
                                guarded(context, () => store.follow(tag)),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 18),
                  Text(
                      'Reading text size · ${(store.textScale * 100).round()}%'),
                  Slider(
                    value: store.textScale.clamp(0.8, 1.6).toDouble(),
                    min: 0.8,
                    max: 1.6,
                    divisions: 8,
                    onChanged: (v) {
                      store.previewTextScale(v);
                    },
                    onChangeEnd: (_) => guarded(context, store.save),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Weekly digest'),
                    subtitle: const Text('Receive study notifications'),
                    value: store.digest,
                    onChanged: (v) =>
                        guarded(context, () => store.setDigest(v)),
                  ),
                  const Divider(),
                  OutlinedButton.icon(
                    onPressed: () => guarded(context, store.logout),
                    icon: const Icon(Icons.logout),
                    label: const Text('Log out'),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
