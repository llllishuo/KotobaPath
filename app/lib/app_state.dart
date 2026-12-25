// 言路 KotobaPath 应用状态、学习计划与间隔复习
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'backup_merge.dart';
import 'models.dart';

class AppSettings {
  String goal;
  int dailyMinutes;
  List<int> weekdays;
  String preference;
  bool onboardingDone;
  bool darkMode;
  bool showRomaji;
  bool ttsEnabled;
  String reviewerName;
  String webDavUrl;
  String webDavUser;

  AppSettings({
    this.goal = '日常生活',
    this.dailyMinutes = 15,
    this.weekdays = const [1, 2, 3, 4, 5, 6, 7],
    this.preference = '均衡',
    this.onboardingDone = false,
    this.darkMode = false,
    this.showRomaji = true,
    this.ttsEnabled = true,
    this.reviewerName = '',
    this.webDavUrl = '',
    this.webDavUser = '',
  });

  Map<String, dynamic> toJson() => {
        'goal': goal,
        'dailyMinutes': dailyMinutes,
        'weekdays': weekdays,
        'preference': preference,
        'onboardingDone': onboardingDone,
        'darkMode': darkMode,
        'showRomaji': showRomaji,
        'ttsEnabled': ttsEnabled,
        'reviewerName': reviewerName,
        'webDavUrl': webDavUrl,
        'webDavUser': webDavUser,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        goal: j['goal'] as String? ?? '日常生活',
        dailyMinutes: j['dailyMinutes'] as int? ?? 15,
        weekdays: (j['weekdays'] as List?)
                ?.map((e) => e as int)
                .toList() ??
            [1, 2, 3, 4, 5, 6, 7],
        preference: j['preference'] as String? ?? '均衡',
        onboardingDone: j['onboardingDone'] as bool? ?? false,
        darkMode: j['darkMode'] as bool? ?? false,
        showRomaji: j['showRomaji'] as bool? ?? true,
        ttsEnabled: j['ttsEnabled'] as bool? ?? true,
        reviewerName: j['reviewerName'] as String? ?? '',
        webDavUrl: j['webDavUrl'] as String? ?? '',
        webDavUser: j['webDavUser'] as String? ?? '',
      );
}

class DailyTask {
  final String id;
  final String title;
  final String subtitle;
  final int count;
  final String kind;
  DailyTask({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.count,
    required this.kind,
  });
}

class AppState extends ChangeNotifier {
  final ContentRepository repo;
  AppSettings settings;
  Map<String, StudyProgress> progress;
  Set<String> favorites;
  Set<String> completedDialogues;
  Map<String, int> shadowingRatings;
  Map<String, String> reviewStatuses;
  Map<String, String> reviewComments;
  Map<String, String> reviewUpdated;
  Map<String, int> studyLog;
  Map<String, bool> todayTaskDone;
  String todayTaskDate;
  int totalAnswered;
  int totalCorrect;
  String? _storagePath;
  Timer? _saveTimer;
  bool storageAvailable = true;

  AppState._({
    required this.repo,
    required this.settings,
    required this.progress,
    required this.favorites,
    required this.completedDialogues,
    required this.shadowingRatings,
    required this.reviewStatuses,
    required this.reviewComments,
    required this.reviewUpdated,
    required this.studyLog,
    required this.todayTaskDone,
    required this.todayTaskDate,
    this.totalAnswered = 0,
    this.totalCorrect = 0,
  });

  factory AppState.memory(ContentRepository repo) {
    final state = AppState._(
      repo: repo,
      settings: AppSettings(),
      progress: {},
      favorites: {},
      completedDialogues: {},
      shadowingRatings: {},
      reviewStatuses: {},
      reviewComments: {},
      reviewUpdated: {},
      studyLog: {},
      todayTaskDone: {},
      todayTaskDate: dayKey(DateTime.now()),
    );
    state.storageAvailable = false;
    return state;
  }

  static Future<AppState> load(ContentRepository repo) async {    var settings = AppSettings();
    var progress = <String, StudyProgress>{};
    var favorites = <String>{};
    var completedDialogues = <String>{};
    var shadowingRatings = <String, int>{};
    var reviewStatuses = <String, String>{};
    var reviewComments = <String, String>{};
    var reviewUpdated = <String, String>{};
    var studyLog = <String, int>{};
    var done = <String, bool>{};
    var date = dayKey(DateTime.now());
    var totalAnswered = 0;
    var totalCorrect = 0;
    String? path;
    var available = true;
    try {
      final dir = await getApplicationSupportDirectory();
      final file = File('${dir.path}${Platform.pathSeparator}kotobapath_state.json');
      path = file.path;
      if (await file.exists()) {
        final map = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
        settings = AppSettings.fromJson(map['settings'] as Map<String, dynamic>? ?? {});
        final p = map['progress'] as Map<String, dynamic>? ?? {};
        progress = p.map((k, v) => MapEntry(k, StudyProgress.fromJson(v as Map<String, dynamic>)));
        favorites = ((map['favorites'] as List?) ?? []).map((e) => e as String).toSet();
        completedDialogues = ((map['completedDialogues'] as List?) ?? []).map((e) => e as String).toSet();
        shadowingRatings = ((map['shadowingRatings'] as Map?) ?? {}).map((k, v) => MapEntry(k as String, v as int));
        reviewStatuses = ((map['reviewStatuses'] as Map?) ?? {}).map((k, v) => MapEntry(k as String, v as String));
        reviewComments = ((map['reviewComments'] as Map?) ?? {}).map((k, v) => MapEntry(k as String, v as String));
        reviewUpdated = ((map['reviewUpdated'] as Map?) ?? {}).map((k, v) => MapEntry(k as String, v as String));
        studyLog = ((map['studyLog'] as Map?) ?? {}).map((k, v) => MapEntry(k as String, v as int));
        totalAnswered = map['totalAnswered'] as int? ?? 0;
        totalCorrect = map['totalCorrect'] as int? ?? 0;
        done = ((map['todayTaskDone'] as Map?) ?? {}).map((k, v) => MapEntry(k as String, v as bool));
        date = map['todayTaskDate'] as String? ?? date;
      }
    } catch (_) {
      available = false;
    }
    final state = AppState._(
      repo: repo,
      settings: settings,
      progress: progress,
      favorites: favorites,
      completedDialogues: completedDialogues,
      shadowingRatings: shadowingRatings,
      reviewStatuses: reviewStatuses,
      reviewComments: reviewComments,
      reviewUpdated: reviewUpdated,
      studyLog: studyLog,
      todayTaskDone: done,
      todayTaskDate: date,
      totalAnswered: totalAnswered,
      totalCorrect: totalCorrect,
    );
    state._storagePath = path;
    state.storageAvailable = available;
    state._resetTasksIfNewDay();
    return state;
  }

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _resetTasksIfNewDay() {
    final today = dayKey(DateTime.now());
    if (todayTaskDate != today) {
      todayTaskDate = today;
      todayTaskDone = {};
    }
  }

  Future<void> _persist() async {
    if (_storagePath == null) return;
    try {
      final file = File(_storagePath!);
      final map = {
        'schema': 1,
        'settings': settings.toJson(),
        'progress': progress.map((k, v) => MapEntry(k, v.toJson())),
        'favorites': favorites.toList(),
        'completedDialogues': completedDialogues.toList(),
        'shadowingRatings': shadowingRatings,
        'reviewStatuses': reviewStatuses,
        'reviewComments': reviewComments,
        'reviewUpdated': reviewUpdated,
        'studyLog': studyLog,
        'totalAnswered': totalAnswered,
        'totalCorrect': totalCorrect,
        'todayTaskDone': todayTaskDone,
        'todayTaskDate': todayTaskDate,
      };
      await file.writeAsString(jsonEncode(map));
    } catch (_) {
      // 存储失败不阻塞学习；桌面/移动端下次写入会重试。
    }
  }

  void _saveSoon() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 250), () {
      unawaited(_persist());
    });
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    unawaited(_persist());
    super.dispose();
  }

  Future<void> saveNow() => _persist();

  void completeOnboarding() {
    settings.onboardingDone = true;
    notifyListeners();
    _saveSoon();
  }

  void updateSettings(void Function(AppSettings s) change) {
    change(settings);
    notifyListeners();
    _saveSoon();
  }

  List<String> get preferredDomains {
    switch (settings.goal) {
      case '旅行日语':
        return ['d01', 'd02', 'd03', 'd04', 'd27', 'd28', 'd36'];
      case '职场商务':
        return ['d21', 'd23', 'd32', 'd25', 'd22', 'd20', 'd24'];
      case '动漫游戏':
        return ['d34', 'd30', 'd33', 'd35', 'd36', 'd12', 'd19'];
      case '系统学习':
        return ['d01', 'd02', 'd03', 'd11', 'd12', 'd20', 'd21', 'd31', 'd32'];
      default:
        return ['d01', 'd02', 'd03', 'd04', 'd05', 'd06', 'd07', 'd31', 'd12', 'd16'];
    }
  }

  bool get isRestDay => !settings.weekdays.contains(DateTime.now().weekday);

  int _taskCount(int base, {int min = 2, int max = 8}) =>
      (base).clamp(min, max);

  List<DailyTask> buildDailyPlan() {
    _resetTasksIfNewDay();
    final dueKeys = dueItems;
    final reviewCount = dueKeys.isEmpty ? 5 : _taskCount(dueKeys.length, min: 4, max: 12);
    final newCount = _taskCount(settings.dailyMinutes ~/ 5, min: 2, max: 6);
    final kanaCount = _taskCount(settings.dailyMinutes ~/ 3, min: 4, max: 10);
    final wordCount = _taskCount(settings.dailyMinutes ~/ 3, min: 4, max: 10);
    return [
      DailyTask(
        id: 'review',
        title: '今日复习',
        subtitle: dueKeys.isEmpty ? '暂无到期：用薄弱项巩固记忆' : '按到期与薄弱项安排 ${dueKeys.length} 项',
        count: reviewCount,
        kind: 'review',
      ),
      DailyTask(
        id: 'scenes',
        title: '新场景',
        subtitle: '按「${settings.goal}」优先挑 $newCount 个未学场景${settings.preference == '均衡' ? '' : ' · ${settings.preference}'}',
        count: newCount,
        kind: 'scenes',
      ),
      DailyTask(
        id: 'kana',
        title: '假名训练',
        subtitle: '平假名 / 片假名 · $kanaCount 题',
        count: kanaCount,
        kind: 'kana',
      ),
      DailyTask(
        id: 'words',
        title: '单词回忆',
        subtitle: '场景词汇 · $wordCount 题',
        count: wordCount,
        kind: 'words',
      ),
    ];
  }

  void markTaskDone(String id) {
    _resetTasksIfNewDay();
    todayTaskDone[id] = true;
    notifyListeners();
    _saveSoon();
  }

  int get todayDoneCount {
    _resetTasksIfNewDay();
    return todayTaskDone.values.where((v) => v).length.clamp(0, 4);
  }

  StudyProgress progressOf(String key) => progress[key] ?? StudyProgress();

  List<String> get dueItems {
    final now = DateTime.now();
    final out = progress.entries
        .where((e) => e.value.isDue(now))
        .toList()
      ..sort((a, b) => (a.value.due ?? now).compareTo(b.value.due ?? now));
    return out.map((e) => e.key).toList();
  }

  int get dueCount => dueItems.length;

  List<String> get studiedKeys =>
      progress.entries.where((e) => e.value.studied).map((e) => e.key).toList();

  List<String> weakestItems(int limit) {
    final list = progress.entries.where((e) => e.value.studied).toList()
      ..sort((a, b) {
        final box = a.value.box.compareTo(b.value.box);
        if (box != 0) return box;
        return b.value.wrong.compareTo(a.value.wrong);
      });
    return list.take(limit).map((e) => e.key).toList();
  }

  int get studiedSceneCount {
    final ids = <String>{};
    for (final entry in progress.entries) {
      if (!entry.value.studied) continue;
      final key = entry.key;
      if (key.startsWith('scene:')) {
        final parts = key.split(':');
        if (parts.length >= 3) ids.add('${parts[0]}:${parts[1]}:${parts[2]}');
      }
    }
    return ids.length;
  }

  int get masteredItems {
    return progress.values.where((p) => p.studied && p.box >= 3).length;
  }

  int get totalStudied => progress.values.where((p) => p.studied).length;

  int get streak {
    var count = 0;
    var day = DateTime.now();
    // 今天没学但从昨天连续，也显示当前连续天数（不因早上没学而归零）。
    if ((studyLog[dayKey(day)] ?? 0) == 0) {
      day = day.subtract(const Duration(days: 1));
    }
    while ((studyLog[dayKey(day)] ?? 0) > 0) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  List<MapEntry<String, int>> lastSevenDays() {
    final now = DateTime.now();
    final out = <MapEntry<String, int>>[];
    for (var i = 6; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      out.add(MapEntry(dayKey(d), studyLog[dayKey(d)] ?? 0));
    }
    return out;
  }

  void toggleFavorite(String sceneId) {
    if (!favorites.add(sceneId)) favorites.remove(sceneId);
    notifyListeners();
    _saveSoon();
  }

  bool isFavorite(String sceneId) => favorites.contains(sceneId);

  void completeDialogue(String id) {
    if (completedDialogues.add(id)) {
      final today = dayKey(DateTime.now());
      studyLog[today] = (studyLog[today] ?? 0) + 1;
      notifyListeners();
      _saveSoon();
    }
  }

  bool isDialogueDone(String id) => completedDialogues.contains(id);

  int get completedDialogueCount => completedDialogues.length;

  void rateShadowing(String key, int rating) {
    final first = !shadowingRatings.containsKey(key);
    shadowingRatings[key] = rating;
    if (first) {
      final today = dayKey(DateTime.now());
      studyLog[today] = (studyLog[today] ?? 0) + 1;
    }
    notifyListeners();
    _saveSoon();
  }

  int? shadowingRating(String key) => shadowingRatings[key];

  int get shadowingCount => shadowingRatings.length;

  Iterable<String> get reviewKeys sync* {
    for (final s in repo.scenes) {
      yield s.id;
    }
    for (final d in repo.dialogues) {
      yield d.id;
    }
    for (final w in repo.words) {
      yield w.id;
    }
  }

  String reviewStatusOf(String key) => reviewStatuses[key] ?? 'pending';

  void setReviewDecision(String key, String status, String comment) {
    reviewStatuses[key] = status;
    reviewComments[key] = comment.trim();
    reviewUpdated[key] = DateTime.now().toIso8601String();
    notifyListeners();
    _saveSoon();
  }

  int reviewCount(String status) {
    var n = 0;
    for (final key in reviewKeys) {
      if (reviewStatusOf(key) == status) n++;
    }
    return n;
  }

  Map<String, dynamic> exportReviewJson() {
    final decisions = <String, dynamic>{};
    for (final key in reviewKeys) {
      decisions[key] = {
        'status': reviewStatusOf(key),
        'comment': reviewComments[key] ?? '',
        'updatedAt': reviewUpdated[key] ?? '',
      };
    }
    return {
      'version': 1,
      'contentVersion': repo.contentVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'reviewer': settings.reviewerName,
      'decisions': decisions,
    };
  }

  String exportReviewText() =>
      const JsonEncoder.withIndent('  ').convert(exportReviewJson());

  void recordAnswer(String key, bool correct) {
    _resetTasksIfNewDay();
    final p = progress[key] ?? StudyProgress();
    p.correct += correct ? 1 : 0;
    p.wrong += correct ? 0 : 1;
    p.last = DateTime.now();
    if (correct) {
      p.box = (p.box + 1).clamp(0, 5);
      final days = [0, 1, 3, 7, 14, 30][p.box];
      p.due = DateTime.now().add(Duration(days: days == 0 ? 0 : days, minutes: days == 0 ? 10 : 0));
    } else {
      p.box = (p.box - 1).clamp(0, 5);
      p.due = DateTime.now().add(const Duration(minutes: 10));
    }
    progress[key] = p;
    totalAnswered++;
    if (correct) totalCorrect++;
    final today = dayKey(DateTime.now());
    studyLog[today] = (studyLog[today] ?? 0) + 1;
    notifyListeners();
    _saveSoon();
  }

  List<Scene> nextNewScenes(int count) {
    final preferred = preferredDomains;
    final ordered = <Scene>[];
    for (final did in preferred) {
      ordered.addAll(repo.scenesOf(did));
    }
    ordered.addAll(repo.scenes.where((s) => !ordered.contains(s)));
    final out = <Scene>[];
    for (final s in ordered) {
      if (!progressOf(s.politeKey).studied && !progressOf(s.casualKey).studied) {
        out.add(s);
        if (out.length >= count) break;
      }
    }
    if (out.length < count) {
      for (final s in ordered) {
        if (!out.contains(s)) {
          out.add(s);
          if (out.length >= count) break;
        }
      }
    }
    return out;
  }

  List<WordItem> pickWords(int count) {
    final preferred = preferredDomains;
    final words = <WordItem>[];
    for (final did in preferred) {
      words.addAll(repo.wordsOf(did));
    }
    words.addAll(repo.words.where((w) => !words.contains(w)));
    final fresh = words.where((w) => !progressOf(w.id).studied).toList();
    final pool = fresh.isNotEmpty ? fresh : words;
    return pool.take(count).toList();
  }

  List<KanaItem> pickKana(int count) {
    final basic = repo.kana.where((k) => k.basic).toList();
    final fresh = basic.where((k) => !progressOf(k.id).studied).toList();
    final pool = fresh.isNotEmpty ? fresh : basic;
    return pool.take(count).toList();
  }

  Map<String, dynamic> backupJson() => {
        'schema': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'settings': settings.toJson(),
        'progress': progress.map((k, v) => MapEntry(k, v.toJson())),
        'favorites': favorites.toList(),
        'completedDialogues': completedDialogues.toList(),
        'shadowingRatings': shadowingRatings,
        'reviewStatuses': reviewStatuses,
        'reviewComments': reviewComments,
        'reviewUpdated': reviewUpdated,
        'studyLog': studyLog,
        'totalAnswered': totalAnswered,
        'totalCorrect': totalCorrect,
      };

  String exportBackup() => const JsonEncoder.withIndent('  ').convert(backupJson());

  /// 计算本机备份与远端备份的合并结果，但不改动本机状态。
  Map<String, dynamic> mergedBackup(String remoteText) {
    final map = jsonDecode(remoteText) as Map<String, dynamic>;
    if (map['schema'] is! int || map['progress'] is! Map) {
      throw const FormatException('远端备份格式不正确：缺少 schema 或 progress。');
    }
    return mergeBackupMaps(backupJson(), map);
  }

  /// 应用一份已校验/已合并的备份映射，返回 null 表示成功。
  String? applyBackupMap(Map<String, dynamic> map) {
    try {
      if (map['schema'] is! int || map['progress'] is! Map) return '备份格式不正确：缺少 schema 或 progress。';
      final p = map['progress'] as Map<String, dynamic>;
      final parsed = <String, StudyProgress>{};
      for (final e in p.entries) {
        parsed[e.key] = StudyProgress.fromJson(e.value as Map<String, dynamic>);
      }
      progress = parsed;
      settings = AppSettings.fromJson(map['settings'] as Map<String, dynamic>? ?? {});
      favorites = ((map['favorites'] as List?) ?? []).map((e) => e as String).toSet();
      completedDialogues = ((map['completedDialogues'] as List?) ?? []).map((e) => e as String).toSet();
      shadowingRatings = ((map['shadowingRatings'] as Map?) ?? {}).map((k, v) => MapEntry(k as String, v as int));
      reviewStatuses = ((map['reviewStatuses'] as Map?) ?? {}).map((k, v) => MapEntry(k as String, v as String));
      reviewComments = ((map['reviewComments'] as Map?) ?? {}).map((k, v) => MapEntry(k as String, v as String));
      reviewUpdated = ((map['reviewUpdated'] as Map?) ?? {}).map((k, v) => MapEntry(k as String, v as String));
      studyLog = ((map['studyLog'] as Map?) ?? {}).map((k, v) => MapEntry(k as String, v as int));
      totalAnswered = map['totalAnswered'] as int? ?? 0;
      totalCorrect = map['totalCorrect'] as int? ?? 0;
      notifyListeners();
      _saveSoon();
      return null;
    } catch (_) {
      return '无法解析备份：请确认内容是完整 JSON。';
    }
  }

  String? importBackup(String text) {
    try {
      final map = jsonDecode(text) as Map<String, dynamic>;
      return applyBackupMap(map);
    } catch (_) {
      return '无法解析备份：请确认粘贴的是完整 JSON。';
    }
  }
}
