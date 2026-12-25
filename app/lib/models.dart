// 言路 KotobaPath 数据模型与内容仓库
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class ContentRepository {
  final Map<String, dynamic> raw;
  final List<Domain> domains;
  final List<Scene> scenes;
  final List<WordItem> words;
  final List<KanaItem> kana;
  final List<KeigoCategory> keigoCategories;
  final List<VerbForm> verbs;
  final List<FormRule> formRules;
  final List<Dialogue> dialogues;
  final String reviewStatus;
  final String contentVersion;

  ContentRepository._({
    required this.raw,
    required this.domains,
    required this.scenes,
    required this.words,
    required this.kana,
    required this.keigoCategories,
    required this.verbs,
    required this.formRules,
    required this.dialogues,
    required this.reviewStatus,
    required this.contentVersion,
  });

  static Future<ContentRepository> load() async {
    final str = await rootBundle.loadString('assets/content/curriculum.json');
    final map = json.decode(str) as Map<String, dynamic>;
    final dlgStr = await rootBundle.loadString('assets/content/dialogues.json');
    final dlgMap = json.decode(dlgStr) as Map<String, dynamic>;
    return ContentRepository._(
      raw: map,
      domains: (map['domains'] as List).map((e) => Domain.fromJson(e)).toList(),
      scenes: (map['scenes'] as List).map((e) => Scene.fromJson(e)).toList(),
      words: (map['words'] as List).map((e) => WordItem.fromJson(e)).toList(),
      kana: (map['kana'] as List).map((e) => KanaItem.fromJson(e)).toList(),
      keigoCategories: (map['keigoCategories'] as List)
          .map((e) => KeigoCategory.fromJson(e))
          .toList(),
      verbs: (map['verbs'] as List).map((e) => VerbForm.fromJson(e)).toList(),
      formRules: (map['formRules'] as List)
          .map((e) => FormRule.fromJson(e))
          .toList(),
      dialogues: (dlgMap['dialogues'] as List)
          .map((e) => Dialogue.fromJson(e))
          .toList(),
      reviewStatus: map['meta']['reviewStatus'] as String? ?? 'draft',
      contentVersion: map['meta']['version'] as String? ?? '0',
    );
  }

  Domain? domainById(String id) {
    for (final d in domains) {
      if (d.id == id) return d;
    }
    return null;
  }

  Scene? sceneById(String id) {
    for (final s in scenes) {
      if (s.id == id) return s;
    }
    return null;
  }

  WordItem? wordById(String id) {
    for (final w in words) {
      if (w.id == id) return w;
    }
    return null;
  }

  KanaItem? kanaById(String id) {
    for (final k in kana) {
      if (k.id == id) return k;
    }
    return null;
  }

  Dialogue? dialogueById(String id) {
    for (final d in dialogues) {
      if (d.id == id) return d;
    }
    return null;
  }

  List<Scene> scenesOf(String domainId) =>
      scenes.where((s) => s.domainId == domainId).toList();

  List<WordItem> wordsOf(String domainId) =>
      words.where((w) => w.domainId == domainId).toList();

  List<String> get groups {
    final seen = <String>{};
    final out = <String>[];
    for (final d in domains) {
      if (seen.add(d.group)) out.add(d.group);
    }
    return out;
  }
}

class Domain {
  final String id, name, group, icon, tip;
  final int sceneCount;
  Domain({
    required this.id,
    required this.name,
    required this.group,
    required this.icon,
    required this.tip,
    required this.sceneCount,
  });
  factory Domain.fromJson(Map<String, dynamic> j) => Domain(
        id: j['id'] as String,
        name: j['name'] as String,
        group: j['group'] as String,
        icon: j['icon'] as String,
        tip: j['tip'] as String,
        sceneCount: j['sceneCount'] as int? ?? 0,
      );
}

class SceneVariant {
  final String jp, cn, context, style, label;
  SceneVariant({
    required this.jp,
    required this.cn,
    required this.context,
    required this.style,
    required this.label,
  });
  factory SceneVariant.fromJson(Map<String, dynamic> j) => SceneVariant(
        jp: j['jp'] as String,
        cn: j['cn'] as String,
        context: j['context'] as String,
        style: j['style'] as String,
        label: j['label'] as String,
      );
}

class Scene {
  final String id, domainId, domainName, title, level, note;
  final SceneVariant formal, casual;
  Scene({
    required this.id,
    required this.domainId,
    required this.domainName,
    required this.title,
    required this.level,
    required this.note,
    required this.formal,
    required this.casual,
  });
  factory Scene.fromJson(Map<String, dynamic> j) => Scene(
        id: j['id'] as String,
        domainId: j['domainId'] as String,
        domainName: j['domainName'] as String,
        title: j['title'] as String,
        level: j['level'] as String,
        note: j['note'] as String,
        formal: SceneVariant.fromJson(j['formal']),
        casual: SceneVariant.fromJson(j['casual']),
      );
  String get politeKey => '$id:p';
  String get casualKey => '$id:c';
}

class WordItem {
  final String id, domainId, kanji, kana, cn;
  WordItem({
    required this.id,
    required this.domainId,
    required this.kanji,
    required this.kana,
    required this.cn,
  });
  factory WordItem.fromJson(Map<String, dynamic> j) => WordItem(
        id: j['id'] as String,
        domainId: j['domainId'] as String,
        kanji: j['kanji'] as String,
        kana: j['kana'] as String,
        cn: j['cn'] as String,
      );
}

class KanaItem {
  final String id, script, scriptName, row, kana, romaji;
  final bool basic;
  KanaItem({
    required this.id,
    required this.script,
    required this.scriptName,
    required this.row,
    required this.kana,
    required this.romaji,
    required this.basic,
  });
  factory KanaItem.fromJson(Map<String, dynamic> j) => KanaItem(
        id: j['id'] as String,
        script: j['script'] as String,
        scriptName: j['scriptName'] as String,
        row: j['row'] as String,
        kana: j['kana'] as String,
        romaji: j['romaji'] as String,
        basic: j['basic'] as bool,
      );
}

class KeigoCategory {
  final String name, role, examples, note;
  KeigoCategory({
    required this.name,
    required this.role,
    required this.examples,
    required this.note,
  });
  factory KeigoCategory.fromJson(Map<String, dynamic> j) => KeigoCategory(
        name: j['name'] as String,
        role: j['role'] as String,
        examples: j['examples'] as String,
        note: j['note'] as String,
      );
}

class VerbForm {
  final String verb, respect, humble1, humble2, teinei, plain, note;
  VerbForm({
    required this.verb,
    required this.respect,
    required this.humble1,
    required this.humble2,
    required this.teinei,
    required this.plain,
    required this.note,
  });
  factory VerbForm.fromJson(Map<String, dynamic> j) => VerbForm(
        verb: j['verb'] as String,
        respect: j['respect'] as String,
        humble1: j['humble1'] as String,
        humble2: j['humble2'] as String,
        teinei: j['teinei'] as String,
        plain: j['plain'] as String,
        note: j['note'] as String,
      );
}

class FormRule {
  final String pattern, function, example, note;
  FormRule({
    required this.pattern,
    required this.function,
    required this.example,
    required this.note,
  });
  factory FormRule.fromJson(Map<String, dynamic> j) => FormRule(
        pattern: j['pattern'] as String,
        function: j['function'] as String,
        example: j['example'] as String,
        note: j['note'] as String,
      );
}

class StudyProgress {
  int box;
  int correct;
  int wrong;
  DateTime? due;
  DateTime? last;

  StudyProgress({
    this.box = 0,
    this.correct = 0,
    this.wrong = 0,
    this.due,
    this.last,
  });

  Map<String, dynamic> toJson() => {
        'box': box,
        'correct': correct,
        'wrong': wrong,
        'due': due?.toIso8601String(),
        'last': last?.toIso8601String(),
      };

  factory StudyProgress.fromJson(Map<String, dynamic> j) => StudyProgress(
        box: j['box'] as int? ?? 0,
        correct: j['correct'] as int? ?? 0,
        wrong: j['wrong'] as int? ?? 0,
        due: j['due'] == null ? null : DateTime.tryParse(j['due'] as String),
        last: j['last'] == null ? null : DateTime.tryParse(j['last'] as String),
      );

  bool get studied => correct + wrong > 0;
  bool isDue(DateTime now) =>
      studied && (due == null || !due!.isAfter(now));
}

class DialogueChoice {
  final String text, cn, feedback;
  final bool correct;
  DialogueChoice({
    required this.text,
    required this.cn,
    required this.feedback,
    required this.correct,
  });
  factory DialogueChoice.fromJson(Map<String, dynamic> j) => DialogueChoice(
        text: j['text'] as String,
        cn: j['cn'] as String,
        feedback: j['feedback'] as String? ?? '',
        correct: j['correct'] as bool? ?? false,
      );
}

class DialogueTurn {
  final String speaker, jp, cn;
  final List<DialogueChoice> choices;
  DialogueTurn({
    required this.speaker,
    required this.jp,
    required this.cn,
    required this.choices,
  });
  factory DialogueTurn.fromJson(Map<String, dynamic> j) => DialogueTurn(
        speaker: j['speaker'] as String,
        jp: j['jp'] as String,
        cn: j['cn'] as String,
        choices: (j['choices'] as List)
            .map((e) => DialogueChoice.fromJson(e))
            .toList(),
      );
}

class Dialogue {
  final String id, domainId, title, level, style, scene;
  final List<DialogueTurn> turns;
  Dialogue({
    required this.id,
    required this.domainId,
    required this.title,
    required this.level,
    required this.style,
    required this.scene,
    required this.turns,
  });
  factory Dialogue.fromJson(Map<String, dynamic> j) => Dialogue(
        id: j['id'] as String,
        domainId: j['domainId'] as String,
        title: j['title'] as String,
        level: j['level'] as String,
        style: j['style'] as String,
        scene: j['scene'] as String,
        turns: (j['turns'] as List)
            .map((e) => DialogueTurn.fromJson(e))
            .toList(),
      );
}
