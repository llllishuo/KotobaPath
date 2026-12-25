// 练习题生成：场景语体、听辨、回忆、假名、单词与复习
import 'dart:math';

import 'app_state.dart';
import 'models.dart';

enum ExerciseKind {
  registerChoice,
  meaningChoice,
  recall,
  listening,
  dictation,
  kanaToRomaji,
  romajiToKana,
  wordMeaning,
  wordTyping,
  reviewChoice,
  reviewRecall,
}

class Exercise {
  final String id;
  final ExerciseKind kind;
  final String prompt;
  final String? context;
  final String? jp;
  final List<String> options;
  final int? correctIndex;
  final String answer;
  final List<String> accepted;
  final String explanation;
  final String trackingKey;
  final String? audioText;
  final String? hint;
  final bool isInput;

  Exercise({
    required this.id,
    required this.kind,
    required this.prompt,
    this.context,
    this.jp,
    this.options = const [],
    this.correctIndex,
    required this.answer,
    this.accepted = const [],
    required this.explanation,
    required this.trackingKey,
    this.audioText,
    this.hint,
    this.isInput = false,
  });
}

String normalizeAnswer(String input) {
  final sb = StringBuffer();
  for (final r in input.runes) {
    if (r >= 0xFF01 && r <= 0xFF5E) {
      sb.writeCharCode(r - 0xFEE0);
    } else if (r == 0x3000) {
      sb.write(' ');
    } else {
      sb.writeCharCode(r);
    }
  }
  var s = sb.toString().toLowerCase();
  s = s.replaceAll(RegExp(r'[\s。、，,.!?！？「」『』（）()：:；;・]'), '');
  return s;
}

bool checkExercise(Exercise e, {int? selectedIndex, String? text}) {
  if (e.isInput) {
    final n = normalizeAnswer(text ?? '');
    if (n.isEmpty) return false;
    if (normalizeAnswer(e.answer) == n) return true;
    return e.accepted.any((a) => normalizeAnswer(a) == n);
  }
  return selectedIndex != null && selectedIndex == e.correctIndex;
}

class ExerciseFactory {
  final ContentRepository repo;
  final Random _rng;
  ExerciseFactory(this.repo, {int? seed}) : _rng = Random(seed ?? DateTime.now().millisecondsSinceEpoch);

  List<String> _pickDistractors(String correct, List<String> pool, int count) {
    final candidates = pool.where((x) => x.trim().isNotEmpty && x != correct).toSet().toList()..shuffle(_rng);
    final out = <String>[];
    for (final c in candidates) {
      if (!out.contains(c)) out.add(c);
      if (out.length >= count) break;
    }
    if (out.length < count) {
      out.addAll(['以上都不是', '无法判断', '无关选项'].take(count - out.length));
    }
    return out;
  }

  Exercise _choice({
    required String id,
    required ExerciseKind kind,
    required String prompt,
    required String correct,
    required List<String> distractors,
    required String explanation,
    required String trackingKey,
    String? context,
    String? jp,
    String? audioText,
    String? hint,
  }) {
    final opts = [correct, ...distractors]..shuffle(_rng);
    return Exercise(
      id: id,
      kind: kind,
      prompt: prompt,
      context: context,
      jp: jp,
      options: opts,
      correctIndex: opts.indexOf(correct),
      answer: correct,
      explanation: explanation,
      trackingKey: trackingKey,
      audioText: audioText,
      hint: hint,
    );
  }

  Exercise registerChoice(Scene s, {bool preferFormal = true}) {
    final wantFormal = _rng.nextBool();
    final correct = wantFormal ? s.formal : s.casual;
    final other = wantFormal ? s.casual : s.formal;
    final ctx = correct.context;
    return _choice(
      id: '${s.id}:reg:${_rng.nextInt(1 << 30)}',
      kind: ExerciseKind.registerChoice,
      prompt: '在以下人物与场合中，哪一句更合适？',
      context: ctx,
      correct: correct.jp,
      distractors: [other.jp],
      explanation: '这里应使用「${correct.label}」。${s.note}',
      trackingKey: wantFormal ? s.politeKey : s.casualKey,
    );
  }

  Exercise meaningChoice(Scene s, SceneVariant v, String trackingKey) {
    final pool = <String>[];
    for (final o in repo.scenes) {
      if (o.id == s.id) continue;
      pool..add(o.formal.cn)..add(o.casual.cn);
    }
    final ds = _pickDistractors(v.cn, pool, 2);
    return _choice(
      id: '${s.id}:meaning:$trackingKey:${_rng.nextInt(1 << 30)}',
      kind: ExerciseKind.meaningChoice,
      prompt: '「${v.jp}」最接近哪个意思？',
      context: v.context,
      jp: v.jp,
      correct: v.cn,
      distractors: ds,
      explanation: '${v.label}（${v.context}）：${v.jp} = ${v.cn}\n${s.note}',
      trackingKey: trackingKey,
      audioText: v.jp,
    );
  }

  Exercise recall(Scene s, SceneVariant v, String trackingKey) {
    return Exercise(
      id: '${s.id}:recall:$trackingKey:${_rng.nextInt(1 << 30)}',
      kind: ExerciseKind.recall,
      prompt: '请用日语表达：${v.cn}',
      context: v.context,
      answer: v.jp,
      accepted: [v.jp.replaceAll('。', ''), v.jp.replaceAll('？', ''), v.jp.replaceAll('！', '')],
      explanation: '参考表达（${v.label}）：${v.jp}\n${s.note}\n提示：先确认对象、场合和语体，再检查词形。',
      trackingKey: trackingKey,
      audioText: v.jp,
      hint: '${v.label} · ${v.style} · 句长 ${v.jp.characters} 字',
    );
  }

  Exercise listening(Scene s, SceneVariant v, String trackingKey) {
    final pool = <String>[];
    for (final o in repo.scenes) {
      if (o.id == s.id) continue;
      pool..add(o.formal.cn)..add(o.casual.cn);
    }
    final ds = _pickDistractors(v.cn, pool, 2);
    return _choice(
      id: '${s.id}:listen:$trackingKey:${_rng.nextInt(1 << 30)}',
      kind: ExerciseKind.listening,
      prompt: '听日语，选择最接近的中文意思。',
      context: v.context,
      correct: v.cn,
      distractors: ds,
      explanation: '原句：${v.jp}\n${v.context} · ${v.label}',
      trackingKey: trackingKey,
      audioText: v.jp,
      hint: '听不清可重复播放；无语音时先看提示中的语境线索。',
    );
  }

  /// 整句听写：只给音频和场合线索，要求写出完整的日语句子。
  Exercise dictation(Scene s, SceneVariant v, String trackingKey) {
    return Exercise(
      id: '${s.id}:dictation:$trackingKey:${_rng.nextInt(1 << 30)}',
      kind: ExerciseKind.dictation,
      prompt: '整句听写：点击播放，写下你听到的完整句子。',
      context: v.context,
      answer: v.jp,
      accepted: [v.jp.replaceAll('。', ''), v.jp.replaceAll('？', ''), v.jp.replaceAll('！', '')],
      explanation: '听写原句（${v.label}）：${v.jp}\n中文：${v.cn}\n${s.note}',
      trackingKey: trackingKey,
      audioText: v.jp,
      hint: '${v.label} · ${v.style} · 句长 ${v.jp.characters} 字 · 先听整句，再按语块写。',
      isInput: true,
    );
  }

  List<Exercise> sceneSession(Scene s, {bool compact = false, String preference = '均衡'}) {
    if (compact) {
      final list = <Exercise>[registerChoice(s)];
      if (preference == '听力优先') {
        list.add(listening(s, s.formal, s.politeKey));
        list.add(dictation(s, s.formal, s.politeKey));
      } else if (preference == '键盘输入') {
        list.add(recall(s, s.formal, s.politeKey));
        list.add(dictation(s, s.formal, s.politeKey));
      } else {
        list.add(meaningChoice(s, s.formal, s.politeKey));
        list.add(recall(s, s.formal, s.politeKey));
      }
      list.shuffle(_rng);
      return list;
    }
    final list = <Exercise>[
      registerChoice(s),
      meaningChoice(s, s.formal, s.politeKey),
      meaningChoice(s, s.casual, s.casualKey),
      recall(s, s.formal, s.politeKey),
      recall(s, s.casual, s.casualKey),
      listening(s, s.formal, s.politeKey),
      dictation(s, s.formal, s.politeKey),
      dictation(s, s.casual, s.casualKey),
    ];
    list.shuffle(_rng);
    return list;
  }

  Exercise kanaExercise(KanaItem k, List<KanaItem> pool) {
    final toRomaji = _rng.nextBool();
    if (toRomaji) {
      final correct = k.romaji;
      final ds = _pickDistractors(correct, pool.where((x) => x.script == k.script).map((x) => x.romaji).toList(), 3);
      return _choice(
        id: '${k.id}:kana:${_rng.nextInt(1 << 30)}',
        kind: ExerciseKind.kanaToRomaji,
        prompt: '这个假名怎么读？',
        jp: k.kana,
        correct: correct,
        distractors: ds,
        explanation: '${k.kana}（${k.scriptName} · ${k.row}）读作 ${k.romaji}',
        trackingKey: k.id,
        audioText: k.kana,
      );
    } else {
      final correct = k.kana;
      final ds = _pickDistractors(correct, pool.where((x) => x.script == k.script).map((x) => x.kana).toList(), 3);
      return _choice(
        id: '${k.id}:kanaR:${_rng.nextInt(1 << 30)}',
        kind: ExerciseKind.romajiToKana,
        prompt: '「${k.romaji}」对应哪个假名？',
        correct: correct,
        distractors: ds,
        explanation: '${k.romaji} → ${k.kana}（${k.scriptName} · ${k.row}）',
        trackingKey: k.id,
        audioText: k.kana,
      );
    }
  }

  List<Exercise> kanaSession(List<KanaItem> items) {
    final pool = repo.kana.toList();
    return items.map((k) => kanaExercise(k, pool)).toList()..shuffle(_rng);
  }

  Exercise wordExercise(WordItem w, List<WordItem> pool) {
    final typing = _rng.nextBool();
    if (typing) {
      return Exercise(
        id: '${w.id}:typing:${_rng.nextInt(1 << 30)}',
        kind: ExerciseKind.wordTyping,
        prompt: '写出「${w.cn}」的假名读音',
        hint: '汉字：${w.kanji}',
        answer: w.kana,
        accepted: [w.kana, w.kanji],
        explanation: '${w.kanji}（${w.kana}）＝ ${w.cn}',
        trackingKey: w.id,
        audioText: w.kana,
        isInput: true,
      );
    }
    final ds = _pickDistractors(w.cn, pool.map((x) => x.cn).toList(), 2);
    return _choice(
      id: '${w.id}:meaning:${_rng.nextInt(1 << 30)}',
      kind: ExerciseKind.wordMeaning,
      prompt: '「${w.kanji}」的意思是？',
      jp: w.kanji,
      correct: w.cn,
      distractors: ds,
      explanation: '${w.kanji}（${w.kana}）＝ ${w.cn}',
      trackingKey: w.id,
      audioText: w.kanji,
    );
  }

  List<Exercise> wordSession(List<WordItem> items) {
    final pool = repo.words.toList();
    return items.map((w) => wordExercise(w, pool)).toList()..shuffle(_rng);
  }

  List<Exercise> reviewSession(AppState state, {int limit = 12, bool onlyDue = false}) {
    final keys = <String>[];
    for (final k in state.dueItems) {
      if (keys.length >= limit) break;
      keys.add(k);
    }
    if (!onlyDue) {
      for (final k in state.weakestItems(limit * 2)) {
        if (keys.length >= limit) break;
        if (!keys.contains(k)) keys.add(k);
      }
    }
    final out = <Exercise>[];
    for (final key in keys) {
      final e = exerciseForKey(key, preference: state.settings.preference);
      if (e != null) out.add(e);
    }
    return out;
  }

  Exercise? exerciseForKey(String key, {String preference = '均衡'}) {
    if (key.startsWith('scene:')) {
      final parts = key.split(':');
      if (parts.length < 4) return null;
      final sid = parts.sublist(0, 3).join(':');
      final s = repo.sceneById(sid);
      if (s == null) return null;
      final formal = parts.last == 'p';
      final v = formal ? s.formal : s.casual;
      final tracked = formal ? s.politeKey : s.casualKey;
      if (preference == '听力优先') {
        return _rng.nextInt(5) == 0 ? listening(s, v, tracked) : dictation(s, v, tracked);
      }
      if (preference == '键盘输入') {
        return _rng.nextInt(5) == 0 ? recall(s, v, tracked) : dictation(s, v, tracked);
      }
      final r = _rng.nextInt(5);
      if (r == 0) return dictation(s, v, tracked);
      return _rng.nextBool() ? meaningChoice(s, v, tracked) : recall(s, v, tracked);
    }
    if (key.startsWith('kana:')) {
      final k = repo.kanaById(key);
      if (k == null) return null;
      return kanaExercise(k, repo.kana);
    }
    if (key.startsWith('word:')) {
      final w = repo.wordById(key);
      if (w == null) return null;
      return wordExercise(w, repo.words);
    }
    return null;
  }

  List<Exercise> sessionForTask(DailyTask task, AppState state) {
    switch (task.kind) {
      case 'review':
        return reviewSession(state, limit: task.count);
      case 'scenes':
        final scenes = state.nextNewScenes(task.count);
        final out = <Exercise>[];
        for (final s in scenes) {
          out.addAll(sceneSession(s, compact: true, preference: state.settings.preference));
        }
        return out;
      case 'kana':
        return kanaSession(state.pickKana(task.count));
      case 'words':
        return wordSession(state.pickWords(task.count));
      case 'mixed':
        return mixedSession(state, task.count);
      default:
        return [];
    }
  }

  List<Exercise> listeningSession(int count) {
    final pool = repo.scenes.toList()..shuffle(_rng);
    return pool.take(count).map((s) {
      final formal = _rng.nextBool();
      final v = formal ? s.formal : s.casual;
      return listening(s, v, formal ? s.politeKey : s.casualKey);
    }).toList();
  }

  List<Exercise> dictationSession(int count) {
    final pool = repo.scenes.toList()..shuffle(_rng);
    return pool.take(count).map((s) {
      final formal = _rng.nextBool();
      final v = formal ? s.formal : s.casual;
      return dictation(s, v, formal ? s.politeKey : s.casualKey);
    }).toList();
  }

  List<Exercise> registerSession(int count) {
    final pool = repo.scenes.toList()..shuffle(_rng);
    return pool.take(count).map((s) => registerChoice(s)).toList();
  }

  List<Exercise> mixedSession(AppState state, int count) {
    final out = <Exercise>[];
    final pool = repo.scenes.toList()..shuffle(_rng);
    final preference = state.settings.preference;
    var i = 0;
    while (out.length < count && i < pool.length) {
      final s = pool[i++];
      final r = _rng.nextInt(100);
      Exercise sceneVariant() {
        final formal = _rng.nextBool();
        final v = formal ? s.formal : s.casual;
        final key = formal ? s.politeKey : s.casualKey;
        if (preference == '听力优先') {
          return r < 55 ? listening(s, v, key) : dictation(s, v, key);
        }
        if (preference == '键盘输入') {
          return r < 55 ? recall(s, v, key) : dictation(s, v, key);
        }
        return r < 55 ? meaningChoice(s, v, key) : recall(s, v, key);
      }

      if (r < 18) {
        out.add(registerChoice(s));
      } else if (r < 88) {
        out.add(sceneVariant());
      } else {
        out.add(kanaExercise(repo.kana[_rng.nextInt(repo.kana.length)], repo.kana));
      }
    }
    out.shuffle(_rng);
    return out;
  }
}

extension on String {
  int get characters => runes.length;
}
