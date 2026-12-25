import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kotobapath/app_state.dart';
import 'package:kotobapath/backup_merge.dart';
import 'package:kotobapath/exercises.dart';
import 'package:kotobapath/main.dart';
import 'package:kotobapath/models.dart';
import 'package:kotobapath/pronunciation.dart';
import 'package:kotobapath/screens/dialogues.dart';
import 'package:kotobapath/screens/shadowing.dart';
import 'package:kotobapath/screens/review_mode.dart';
import 'package:kotobapath/screens/sync.dart';
import 'package:kotobapath/webdav_sync.dart';

void main() {
  late ContentRepository repo;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    repo = await ContentRepository.load();
  });

  test('curriculum seed has expected coverage and unique ids', () {
    final map = jsonDecode(File('assets/content/curriculum.json').readAsStringSync())
        as Map<String, dynamic>;
    expect((map['domains'] as List).length, 38);
    expect((map['scenes'] as List).length, 200);
    expect((map['words'] as List).length, 190);
    expect((map['kana'] as List).length, 142);
    final ids = (map['scenes'] as List).map((e) => e['id'] as String).toSet();
    expect(ids.length, 200);
    for (final s in map['scenes'] as List) {
      expect((s['formal'] as Map)['jp'], isNotEmpty);
      expect((s['casual'] as Map)['jp'], isNotEmpty);
      expect((s['formal'] as Map)['cn'], isNotEmpty);
      expect((s['casual'] as Map)['cn'], isNotEmpty);
    }
    final dlgMap = jsonDecode(File('assets/content/dialogues.json').readAsStringSync())
        as Map<String, dynamic>;
    final dialogues = dlgMap['dialogues'] as List;
    expect(dialogues.length, 13);
    var turns = 0;
    for (final d in dialogues) {
      for (final t in d['turns'] as List) {
        turns++;
        final choices = t['choices'] as List;
        expect(choices.length, greaterThanOrEqualTo(2));
        expect(choices.where((c) => c['correct'] == true).length, 1);
        expect(t['jp'], isNotEmpty);
        expect(t['cn'], isNotEmpty);
      }
    }
    expect(turns, 41);
  });

  test('answer normalization handles punctuation and full-width characters', () {
    expect(normalizeAnswer(' ＡＢＣ！ '), 'abc');
    expect(normalizeAnswer('持ち帰りでお願いします。'), '持ち帰りでお願いします');
  });

  test('input exercise accepts answer without final punctuation', () {
    final e = Exercise(
      id: 't',
      kind: ExerciseKind.recall,
      prompt: 'test',
      answer: '持ち帰りでお願いします。',
      explanation: '',
      trackingKey: 'k',
      isInput: true,
    );
    expect(checkExercise(e, text: '持ち帰りでお願いします'), isTrue);
    expect(checkExercise(e, text: '持ち帰り'), isFalse);
  });

  test('dictation hides the sentence, uses audio, and checks typed text', () {
    final s = repo.scenes.first;
    final factory = ExerciseFactory(repo, seed: 7);
    final e = factory.dictation(s, s.formal, s.politeKey);
    expect(e.kind, ExerciseKind.dictation);
    expect(e.isInput, isTrue);
    expect(e.jp, isNull);
    expect(e.audioText, s.formal.jp);
    expect(e.prompt.contains('听写'), isTrue);
    expect(checkExercise(e, text: s.formal.jp), isTrue);
    expect(checkExercise(e, text: s.formal.jp.replaceAll('。', '')), isTrue);
    expect(checkExercise(e, text: 'まったく違う文'), isFalse);
    final session = factory.dictationSession(6);
    expect(session.length, 6);
    expect(session.every((x) => x.kind == ExerciseKind.dictation && x.isInput), isTrue);
  });

  test('learning preference changes the practice mix', () {
    final s = repo.scenes.first;
    final balanced = ExerciseFactory(repo, seed: 1).sceneSession(s, compact: true);
    final listening = ExerciseFactory(repo, seed: 1).sceneSession(s, compact: true, preference: '听力优先');
    final keyboard = ExerciseFactory(repo, seed: 1).sceneSession(s, compact: true, preference: '键盘输入');
    expect(balanced.map((e) => e.kind).toSet(), {
      ExerciseKind.registerChoice,
      ExerciseKind.meaningChoice,
      ExerciseKind.recall,
    });
    expect(listening.map((e) => e.kind).toSet(), {
      ExerciseKind.registerChoice,
      ExerciseKind.listening,
      ExerciseKind.dictation,
    });
    expect(keyboard.map((e) => e.kind).toSet(), {
      ExerciseKind.registerChoice,
      ExerciseKind.recall,
      ExerciseKind.dictation,
    });
    for (var i = 0; i < 12; i++) {
      final e = ExerciseFactory(repo, seed: i).exerciseForKey(s.politeKey, preference: '听力优先');
      expect(e!.kind, anyOf(ExerciseKind.listening, ExerciseKind.dictation));
    }
  });

  test('speech recognition match is textual and punctuation-tolerant', () {
    expect(pronunciationSimilarity('持ち帰りでお願いします', '持ち帰りでお願いします。'), 1.0);
    expect(pronunciationSimilarity('持ち帰りでお願いします', '持ち帰りでおねがいします'), lessThan(1.0));
    expect(pronunciationSimilarity('持ち帰りでお願いします', 'ぜんぜんちがう'), lessThan(0.5));
    expect(similarityFeedback(0.9), contains('高度接近'));
    expect(similarityFeedback(0.2), contains('差异较大'));
  });

  test('Android manifest declares network, microphone, and speech recognition', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android.permission.INTERNET'));
    expect(manifest, contains('android.permission.RECORD_AUDIO'));
    expect(manifest, contains('android.speech.RecognitionService'));
    expect(manifest, contains('android.intent.action.TTS_SERVICE'));
  });

  testWidgets('onboarding starts daily plan and all main tabs render', (tester) async {
    final state = AppState.memory(repo);
    await tester.pumpWidget(KotobaApp(repo: repo, state: state));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('开始学习'), findsOneWidget);
    await tester.tap(find.text('开始学习'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('今日学习计划'), findsOneWidget);

    for (final tab in ['场景库', '练习', '复习', '我的']) {
      await tester.tap(find.text(tab).last);
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(find.text('我的学习'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('dialogue player advances on the correct response', (tester) async {
    final state = AppState.memory(repo);
    state.settings.ttsEnabled = false;
    final d = repo.dialogues.first;
    await tester.pumpWidget(MaterialApp(home: DialoguePlayerPage(dialogue: d, state: state)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(d.turns[0].jp), findsOneWidget);
    final correct = d.turns[0].choices.firstWhere((c) => c.correct);
    await tester.tap(find.text(correct.text));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(d.turns[1].jp), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('dialogue free-answer mode accepts the reference response', (tester) async {
    final state = AppState.memory(repo);
    state.settings.ttsEnabled = false;
    final d = repo.dialogues.first;
    await tester.pumpWidget(MaterialApp(home: DialoguePlayerPage(dialogue: d, state: state)));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byTooltip('切换到自由回答模式'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('自由回答（参考比对）'), findsOneWidget);
    final correct = d.turns[0].choices.firstWhere((c) => c.correct);
    await tester.enterText(find.byType(TextField), correct.text);
    await tester.tap(find.text('提交回答'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(d.turns[1].jp), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('shadowing page renders and records a self-rating', (tester) async {
    final state = AppState.memory(repo);
    state.settings.ttsEnabled = false;
    await tester.pumpWidget(MaterialApp(home: ShadowingPage(repo: repo, state: state)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('口语跟读'), findsOneWidget);
    expect(find.text('听范例'), findsOneWidget);
    expect(find.text('开始录音'), findsOneWidget);
    expect(find.text('语音识别检查（实验）'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('比较顺'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('比较顺'));
    await tester.pump();
    expect(state.shadowingCount, 1);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  test('review decisions default to pending and export explicitly', () {
    final state = AppState.memory(repo);
    final total = repo.scenes.length + repo.dialogues.length + repo.words.length;
    expect(state.reviewCount('pending'), total);
    final id = repo.scenes.first.id;
    state.setReviewDecision(id, 'needs-change', '敬语方向需母语确认');
    expect(state.reviewCount('needs-change'), 1);
    expect(state.reviewCount('pending'), total - 1);
    final exported = state.exportReviewJson();
    expect(exported['version'], 1);
    expect((exported['decisions'] as Map).length, total);
    expect(exported['decisions'][id]['status'], 'needs-change');
    expect(exported['decisions'][id]['comment'], '敬语方向需母语确认');
  });

  testWidgets('review mode can save a scene decision', (tester) async {
    final state = AppState.memory(repo);
    final scene = repo.scenes.first;
    await tester.pumpWidget(MaterialApp(home: ReviewModePage(repo: repo, state: state)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('内容审校（本地）'), findsOneWidget);
    expect(find.text('场景 200'), findsOneWidget);
    await tester.tap(find.text('${scene.domainName} · ${scene.title}').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('保存审校决定'), findsOneWidget);
    await tester.tap(find.text('需修改').last);
    await tester.pump();
    await tester.enterText(find.byType(TextField).last, '需要母语审校');
    await tester.tap(find.text('保存审校决定'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(state.reviewStatusOf(scene.id), 'needs-change');
    expect(state.reviewComments[scene.id], '需要母语审校');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('review mode can save a vocabulary decision', (tester) async {
    final state = AppState.memory(repo);
    final word = repo.words.first;
    await tester.pumpWidget(MaterialApp(home: ReviewModePage(repo: repo, state: state)));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('词汇 190'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(word.kanji).first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('保存审校决定'), findsOneWidget);
    await tester.tap(find.text('需修改').last);
    await tester.pump();
    await tester.enterText(find.byType(TextField).last, '读音需确认');
    await tester.tap(find.text('保存审校决定'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(state.reviewStatusOf(word.id), 'needs-change');
    expect(state.reviewComments[word.id], '读音需确认');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  test('WebDAV upload and download round-trip JSON with basic auth', () async {
    String? stored;
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.method == 'PUT') {
        stored = request.body;
        return http.Response('', 201);
      }
      if (request.method == 'GET') {
        if (stored == null) return http.Response('', 404);
        return http.Response(stored!, 200, headers: {'content-type': 'application/json; charset=utf-8', 'etag': '"v1"'});
      }
      return http.Response('', 405);
    });
    final service = WebDavSyncService(client: client);
    const url = 'https://dav.example.test/KotobaPath/backup.json';
    await service.upload(url: url, username: 'u', password: 'p', jsonText: '{"a":1}');
    expect(requests.first.method, 'PUT');
    expect(stored, '{"a":1}');
    expect(requests.first.headers['authorization'], 'Basic ${base64Encode(utf8.encode('u:p'))}');
    expect(await service.download(url: url, username: 'u', password: 'p'), '{"a":1}');
    final file = await service.fetch(url: url, username: 'u', password: 'p');
    expect(file!.etag, '"v1"');
    await service.upload(url: url, username: 'u', password: 'p', jsonText: '{"a":2}', ifMatch: file.etag);
    expect(requests.last.headers['if-match'], '"v1"');
    expect(stored, '{"a":2}');
    final probe = await service.probe(url: url, username: 'u', password: 'p');
    expect(probe, contains('连接成功'));
    service.close();
  });

  test('backup merge keeps newest progress, unions collections, local settings', () {
    final local = {
      'schema': 1,
      'settings': {'goal': '日常生活', 'dailyMinutes': 15},
      'progress': {
        'a': {'box': 2, 'correct': 3, 'wrong': 0, 'last': '2026-12-20T10:00:00Z'},
        'b': {'box': 1, 'correct': 1, 'wrong': 0, 'last': '2026-12-19T10:00:00Z'},
        'onlyLocal': {'box': 1, 'correct': 1, 'wrong': 0},
      },
      'favorites': ['d1'],
      'completedDialogues': ['dlg1'],
      'shadowingRatings': {'k1': 2},
      'reviewStatuses': {'s1': 'pending', 's2': 'needs-change'},
      'reviewComments': {'s1': '', 's2': '本机意见'},
      'reviewUpdated': {'s1': '2026-12-20T00:00:00Z', 's2': '2026-12-20T00:00:00Z'},
      'studyLog': {'2026-12-20': 5},
      'totalAnswered': 10,
      'totalCorrect': 8,
    };
    final remote = {
      'schema': 1,
      'settings': {'goal': '旅行日语', 'dailyMinutes': 30},
      'progress': {
        'a': {'box': 4, 'correct': 9, 'wrong': 1, 'last': '2026-12-18T10:00:00Z'},
        'b': {'box': 5, 'correct': 8, 'wrong': 1, 'last': '2026-12-21T10:00:00Z'},
      },
      'favorites': ['d2'],
      'completedDialogues': ['dlg2'],
      'shadowingRatings': {'k1': 1, 'k2': 2},
      'reviewStatuses': {'s1': 'approved', 's2': 'approved'},
      'reviewComments': {'s1': 'ok', 's2': '远端意见'},
      'reviewUpdated': {'s1': '2026-12-21T00:00:00Z', 's2': '2026-12-21T00:00:00Z'},
      'studyLog': {'2026-12-20': 9},
      'totalAnswered': 12,
      'totalCorrect': 10,
    };
    final merged = mergeBackupMaps(local, remote);
    expect(merged['settings'], local['settings']);
    expect(merged['progress']['a']['box'], 2);
    expect(merged['progress']['b']['box'], 5);
    expect((merged['progress'] as Map).containsKey('onlyLocal'), isTrue);
    expect(merged['favorites'], ['d1', 'd2']);
    expect(merged['completedDialogues'], ['dlg1', 'dlg2']);
    expect(merged['shadowingRatings'], {'k1': 2, 'k2': 2});
    expect(merged['reviewStatuses']['s2'], 'approved');
    expect(merged['reviewComments']['s2'], '远端意见');
    expect(merged['studyLog'], {'2026-12-20': 9});
    expect(merged['totalAnswered'], 12);
    expect(merged['totalCorrect'], 10);
  });

  testWidgets('sync page renders the manual WebDAV backup controls', (tester) async {
    final state = AppState.memory(repo);
    await tester.pumpWidget(MaterialApp(home: SyncPage(state: state)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('WebDAV 云备份（实验）'), findsOneWidget);
    expect(find.text('测试连接'), findsOneWidget);
    expect(find.text('上传备份'), findsOneWidget);
    expect(find.text('下载并恢复'), findsOneWidget);
    expect(find.text('合并并同步（推荐）'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
