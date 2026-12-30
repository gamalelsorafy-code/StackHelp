import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef Json = Map<String, dynamic>;

class StackApi {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.stackexchange.com/2.3',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      queryParameters: {
        'site': 'stackoverflow',
        if (const String.fromEnvironment('STACK_API_KEY') != '')
          'key': const String.fromEnvironment('STACK_API_KEY'),
      },
    ),
  );
  DateTime? _backoff;
  Future<List<Json>> fetch(String path, [Json params = const {}]) async {
    if (_backoff != null && DateTime.now().isBefore(_backoff!)) {
      throw Exception('Stack Exchange requested a pause. Try again shortly.');
    }
    final response = await _dio.get(path, queryParameters: params);
    final data = Map<String, dynamic>.from(response.data as Map);
    if (data['backoff'] is int) {
      _backoff = DateTime.now().add(Duration(seconds: data['backoff'] as int));
    }
    return (data['items'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<List<Json>> questions({
    String? tag,
    String sort = 'hot',
    String? query,
    bool accepted = false,
    bool unanswered = false,
  }) {
    final searching = query != null;
    return fetch(
      searching
          ? '/search/advanced'
          : unanswered
              ? '/questions/unanswered'
              : '/questions',
      {
        'order': 'desc',
        'sort': sort,
        'pagesize': 30,
        if (tag != null && tag.isNotEmpty) 'tagged': tag,
        if (searching) 'q': query,
        if (accepted) 'accepted': 'true',
      },
    );
  }

  Future<List<Json>> tags() =>
      fetch('/tags', {'sort': 'popular', 'order': 'desc', 'pagesize': 50});
  final Map<String, (DateTime, List<Json>)> _cache = {};
  Future<List<Json>> followedFeed(List<String> tags) async {
    final result = <int, Json>{};
    for (var i = 0; i < tags.length; i += 4) {
      final group = tags.skip(i).take(4);
      final lists = await Future.wait(group.map((tag) async {
        final cached = _cache[tag];
        if (cached != null &&
            DateTime.now().difference(cached.$1).inMinutes < 3) {
          return cached.$2;
        }
        final items = await questions(tag: tag);
        _cache[tag] = (DateTime.now(), items);
        return items;
      }));
      for (final q in lists.expand((e) => e)) {
        result[q['question_id'] as int] = q;
      }
    }
    return result.values.toList()
      ..sort((a, b) =>
          ((b['score'] as num? ?? 0) + (b['answer_count'] as num? ?? 0) * 2)
              .compareTo((a['score'] as num? ?? 0) +
                  (a['answer_count'] as num? ?? 0) * 2));
  }

  Future<List<Json>> weeklyDigest(List<String> tags, {DateTime? now}) async {
    final end = now ?? DateTime.now();
    final start = end.subtract(const Duration(days: 7));
    final from = start.millisecondsSinceEpoch ~/ 1000;
    final until = end.millisecondsSinceEpoch ~/ 1000;
    final questionsById = <int, Json>{};
    final uniqueTags = tags.toSet().toList();
    for (var i = 0; i < uniqueTags.length; i += 4) {
      final results = await Future.wait(uniqueTags.skip(i).take(4).map(
            (tag) => fetch('/questions', {
              'tagged': tag,
              'sort': 'votes',
              'order': 'desc',
              'fromdate': from,
              'todate': until,
              'pagesize': 30,
            }),
          ));
      for (final question in results.expand((items) => items)) {
        final id = question['question_id'];
        final created = question['creation_date'];
        if (id is int &&
            created is num &&
            created >= from &&
            created <= until) {
          questionsById[id] = question;
        }
      }
    }
    return questionsById.values.toList()
      ..sort((a, b) {
        final score =
            (b['score'] as num? ?? 0).compareTo(a['score'] as num? ?? 0);
        return score != 0
            ? score
            : (b['creation_date'] as num).compareTo(a['creation_date'] as num);
      });
  }

  Future<List<Json>> answers(int id) => fetch('/questions/$id/answers', {
        'sort': 'votes',
        'order': 'desc',
        'filter': 'withbody',
        'pagesize': 30,
      });
  Future<Json> detail(int id) async {
    final items = await fetch('/questions/$id', {'filter': 'withbody'});
    if (items.isEmpty) throw Exception('Question unavailable.');
    return items.first;
  }
}

class StudyStore extends ChangeNotifier {
  final SharedPreferences prefs;
  final bool cloud;
  StudyStore(this.prefs, this.cloud);
  bool get onboarded => prefs.getBool('onboarded') ?? false;
  bool get signedIn => cloud
      ? FirebaseAuth.instance.currentUser != null
      : (prefs.getBool('demoSignedIn') ?? false);
  String get name => cloud
      ? (FirebaseAuth.instance.currentUser?.displayName ?? 'Student')
      : (prefs.getString('name') ?? 'Student');
  String get email => cloud
      ? (FirebaseAuth.instance.currentUser?.email ?? '')
      : (prefs.getString('email') ?? '');
  List<String> followed = [];
  List<Json> bookmarks = [];
  List<Json> notes = [];
  bool digest = false;
  double textScale = 1;
  DocumentReference<Map<String, dynamic>> get _doc => FirebaseFirestore.instance
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid);
  Future<void> start() async {
    if (cloud) {
      FirebaseAuth.instance.authStateChanges().listen((_) async {
        await load();
      });
    }
    await load();
  }

  Future<void> load() async {
    Json data = {};
    List<Json>? cloudBookmarks;
    List<Json>? cloudNotes;
    if (cloud && signedIn) {
      final doc = _doc;
      final snapshot = await doc.get();
      data = snapshot.data() ?? {};
      final collections = await Future.wait([
        doc.collection('bookmarks').get(),
        doc.collection('notes').get(),
      ]);
      cloudBookmarks = collections[0].docs.map((d) => d.data()).toList();
      cloudNotes = collections[1].docs.map((d) => d.data()).toList()
        ..sort((a, b) => (b['updatedAt'] ?? '')
            .toString()
            .compareTo((a['updatedAt'] ?? '').toString()));
    } else if (!cloud) {
      data = jsonDecode(prefs.getString('studyData') ?? '{}') as Json;
    }
    followed = List<String>.from(
      data['followed'] ?? ['flutter', 'dart', 'python'],
    );
    bookmarks = cloudBookmarks ??
        (data['bookmarks'] as List? ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
    notes = cloudNotes ??
        (data['notes'] as List? ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
    digest = data['digest'] == true;
    textScale = (data['textScale'] as num? ?? 1).toDouble();
    notifyListeners();
  }

  Future<void> save() async {
    final data = {
      'followed': followed,
      'bookmarks': bookmarks,
      'notes': notes,
      'digest': digest,
      'textScale': textScale,
    };
    if (cloud && signedIn) {
      await _doc.set({
        'followed': followed,
        'digest': digest,
        'textScale': textScale,
        'name': name,
        'email': email,
      }, SetOptions(merge: true));
    } else if (!cloud) {
      await prefs.setString('studyData', jsonEncode(data));
    }
    notifyListeners();
  }

  Future<void> finishOnboarding() async {
    await prefs.setBool('onboarded', true);
    notifyListeners();
  }

  Future<void> login(
    String email,
    String password, {
    String? displayName,
  }) async {
    if (cloud) {
      if (displayName != null) {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);
        await credential.user!.updateDisplayName(displayName);
        await _doc.set({
          'name': displayName,
          'email': email,
        }, SetOptions(merge: true));
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
    } else {
      await prefs.setString('name', displayName ?? email.split('@').first);
      await prefs.setString('email', email);
      await prefs.setBool('demoSignedIn', true);
    }
    await load();
  }

  Future<void> googleLogin() async {
    if (!cloud)
      throw Exception('Google sign-in requires Firebase configuration.');
    const clientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
    final account = await GoogleSignIn(
      serverClientId: clientId.isEmpty ? null : clientId,
    ).signIn();
    if (account == null) return;
    final auth = await account.authentication;
    await FirebaseAuth.instance.signInWithCredential(
      GoogleAuthProvider.credential(
        accessToken: auth.accessToken,
        idToken: auth.idToken,
      ),
    );
    await _doc.set({'name': name, 'email': email}, SetOptions(merge: true));
    await load();
  }

  Future<void> resetPassword(String email) async {
    if (!cloud)
      throw Exception('Password reset requires Firebase configuration.');
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }

  Future<void> logout() async {
    if (cloud) {
      await FirebaseAuth.instance.signOut();
      await GoogleSignIn().signOut();
    } else {
      await prefs.setBool('demoSignedIn', false);
    }
    await load();
  }

  Future<void> follow(String tag) async {
    if (followed.contains(tag)) {
      followed.remove(tag);
    } else {
      followed.add(tag);
    }
    await save();
  }

  String bookmarkKey(Json item) =>
      '${item['answer_id'] != null ? 'a' : 'q'}${item['answer_id'] ?? item['question_id']}';
  bool saved(Json item) =>
      bookmarks.any((e) => bookmarkKey(e) == bookmarkKey(item));
  Future<void> toggleBookmark(Json item) async {
    final key = bookmarkKey(item);
    final wasSaved = saved(item);
    if (cloud && signedIn) {
      final ref = _doc.collection('bookmarks').doc(key);
      if (wasSaved) {
        await ref.delete();
      } else {
        await ref.set(item);
      }
    }
    if (wasSaved) {
      bookmarks.removeWhere((e) => bookmarkKey(e) == bookmarkKey(item));
    } else {
      bookmarks.add(Map<String, dynamic>.from(item));
    }
    await save();
  }

  Future<void> putNote(Json note) async {
    if (cloud && signedIn) {
      await _doc.collection('notes').doc(note['id'] as String).set(note);
    }
    notes.removeWhere((e) => e['id'] == note['id']);
    notes.insert(0, note);
    await save();
  }

  Future<void> deleteNote(String id) async {
    if (cloud && signedIn) await _doc.collection('notes').doc(id).delete();
    notes.removeWhere((n) => n['id'] == id);
    await save();
  }

  void previewTextScale(double value) {
    textScale = value;
    notifyListeners();
  }

  Future<void> setDigest(bool enabled) async {
    if (!cloud)
      throw Exception('Notifications require Firebase configuration.');
    final messaging = FirebaseMessaging.instance;
    if (enabled) {
      final permission = await messaging.requestPermission();
      if (permission.authorizationStatus == AuthorizationStatus.denied)
        throw Exception('Notification permission denied.');
      await messaging.subscribeToTopic('weekly_digest');
    } else {
      await messaging.unsubscribeFromTopic('weekly_digest');
    }
    digest = enabled;
    await save();
  }
}

Future<bool> initializeCloud() async {
  const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  const appId = String.fromEnvironment('FIREBASE_APP_ID');
  const sender = String.fromEnvironment('FIREBASE_SENDER_ID');
  const project = String.fromEnvironment('FIREBASE_PROJECT_ID');
  if ([apiKey, appId, sender, project].any((e) => e.isEmpty)) return false;
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: sender,
      projectId: project,
      storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
    ),
  );
  return true;
}
