// 练习入口、假名表与敬语参考
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../common.dart';
import '../exercises.dart';
import '../models.dart';
import '../speech_service.dart';
import 'dialogues.dart';
import 'practice_session.dart';
import 'shadowing.dart';

class PracticePage extends StatelessWidget {
  final ContentRepository repo;
  final AppState state;
  final ExerciseFactory factory;
  const PracticePage({super.key, required this.repo, required this.state, required this.factory});

  void _start(BuildContext context, String title, List<Exercise> ex) {
    if (ex.isEmpty) {
      showSnack(context, '暂无可开始的练习：先完成一个场景或复习。');
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PracticeSessionPage(title: title, exercises: ex, state: state),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final modes = [
      _Mode('假名训练', '平假名 / 片假名 · 读音与辨认', Icons.translate_rounded, const Color(0xFF1565C0),
          () => _start(context, '假名训练', factory.kanaSession(state.pickKana(8)))),
      _Mode('单词回忆', '场景词汇 · 词义与假名输入', Icons.style_rounded, const Color(0xFFE65100),
          () => _start(context, '单词回忆', factory.wordSession(state.pickWords(8)))),
      _Mode('场景语体', '同一意图，判断对谁该怎么说', Icons.swap_horiz_rounded, kTeal,
          () => _start(context, '场景语体', factory.registerSession(8))),
      _Mode('听音训练', '系统日语语音 · 辨义与语境', Icons.headphones_rounded, const Color(0xFF6A1B9A),
          () => _start(context, '听音训练', factory.listeningSession(6))),
      _Mode('整句听写', '听日语写整句 · 拼写与语体', Icons.keyboard_alt_outlined, const Color(0xFF00695C),
          () => _start(context, '整句听写', factory.dictationSession(6))),
      _Mode('综合挑战', '场景 + 假名混合 · 10 题', Icons.auto_awesome_rounded, const Color(0xFFC2185B),
          () => _start(context, '综合挑战', factory.mixedSession(state, 10))),
      _Mode('到期复习', '按间隔与薄弱项抽取', Icons.replay_rounded, const Color(0xFF00796B),
          () => _start(context, '到期复习', factory.reviewSession(state, limit: 10))),
    ];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
          children: [
            Text('练习', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('不只是选对意思，还要判断“对谁、在哪、用哪种语体”。',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 820 ? 3 : 2;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: modes.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: cols == 3 ? 1.65 : 1.35,
                  ),
                  itemBuilder: (context, i) => _modeCard(context, theme, modes[i]),
                );
              },
            ),
            const SectionHeader('基础学习与参考'),
            _refCard(context, theme, Icons.mic_rounded, '口语跟读', '听范例 → 录音 → 回听 → 自评；录音仅本次临时保存，不是自动发音评分。',
                () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ShadowingPage(repo: repo, state: state)))),
            _refCard(context, theme, Icons.forum_rounded, '多轮情景对话', '${repo.dialogues.length} 个场景 · 连续回应、错误反馈、无字幕挑战。',
                () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DialogueListPage(repo: repo, state: state)))),
            _refCard(context, theme, Icons.grid_view_rounded, '假名表', '平假名、片假名与浊音/半浊音；点按听音，随时开始小测。',
                () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => KanaPage(repo: repo, state: state, factory: factory)))),
            _refCard(context, theme, Icons.menu_book_rounded, '敬语与语体参考', '五类敬语、常用动词对照（尊敬語 / 謙譲語 / 丁寧語）与构词规则。',
                () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => KeigoPage(repo: repo)))),
            const SectionHeader('内容概况'),
            Row(
              children: [
                Expanded(child: _statBox(theme, '${repo.scenes.length}', '场景单元')),
                const SizedBox(width: 8),
                Expanded(child: _statBox(theme, '${repo.words.length}', '词汇')),
                const SizedBox(width: 8),
                Expanded(child: _statBox(theme, '${repo.kana.length}', '假名')),
              ],
            ),
            const SizedBox(height: 12),
            const NoticeBanner('内容版本 0.3.0-seed · AI 样稿待母语审校。系统语音取决于设备是否安装日语语音包；没有语音时自动降级为文字练习。', warn: true),
          ],
        ),
      ),
    );
  }

  Widget _statBox(ThemeData theme, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: kTeal)),
          const SizedBox(height: 2),
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _modeCard(BuildContext context, ThemeData theme, _Mode m) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: m.onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: m.color.withValues(alpha: 0.11), borderRadius: BorderRadius.circular(12)),
              child: Icon(m.icon, color: m.color, size: 22),
            ),
            const Spacer(),
            Text(m.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text(m.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.35, fontSize: 11.5)),
          ],
        ),
      ),
    );
  }

  Widget _refCard(BuildContext context, ThemeData theme, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: kTeal.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: kTeal, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _Mode {
  final String title, subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  _Mode(this.title, this.subtitle, this.icon, this.color, this.onTap);
}

class KanaPage extends StatefulWidget {
  final ContentRepository repo;
  final AppState state;
  final ExerciseFactory factory;
  const KanaPage({super.key, required this.repo, required this.state, required this.factory});

  @override
  State<KanaPage> createState() => _KanaPageState();
}

class _KanaPageState extends State<KanaPage> {
  bool katakana = false;
  bool voiced = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final script = katakana ? 'katakana' : 'hiragana';
    final items = widget.repo.kana.where((k) => k.script == script && k.basic == !voiced).toList();
    final rows = <String, List<KanaItem>>{};
    for (final k in items) {
      rows.putIfAbsent(k.row, () => []).add(k);
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('假名表'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: () {
                final testItems = items.toList()..shuffle();
                final ex = widget.factory.kanaSession(testItems.take(8).toList());
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => PracticeSessionPage(title: '假名小测', exercises: ex, state: widget.state),
                ));
              },
              icon: const Icon(Icons.play_arrow_rounded, size: 18),
              label: const Text('小测 8 题'),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('平假名')),
                        ButtonSegment(value: true, label: Text('片假名')),
                      ],
                      selected: {katakana},
                      onSelectionChanged: (s) => setState(() => katakana = s.first),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilterChip(
                    label: const Text('浊音/半浊音'),
                    selected: voiced,
                    onSelected: (v) => setState(() => voiced = v),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(widget.state.settings.showRomaji ? '点按假名听音；下方显示罗马字。' : '点按假名听音；罗马字已关闭。',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 10),
              ...rows.entries.map((entry) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.key, style: theme.textTheme.labelMedium?.copyWith(color: kTeal, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: entry.value.map((k) {
                            return InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () async {
                                final ok = await SpeechService.instance.speak(k.kana);
                                if (!ok && context.mounted) showSnack(context, '系统日语语音不可用。');
                              },
                              child: Container(
                                width: 62,
                                padding: const EdgeInsets.symmetric(vertical: 9),
                                decoration: BoxDecoration(
                                  color: kTeal.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  children: [
                                    Text(k.kana, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w700, height: 1.15)),
                                    const SizedBox(height: 3),
                                    if (widget.state.settings.showRomaji)
                                      Text(k.romaji, style: const TextStyle(fontSize: 12, color: kTeal, fontWeight: FontWeight.w600))
                                    else
                                      const SizedBox(height: 14),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  )),
              const NoticeBanner('假名基本表各 46 个；浊音/半浊音 25 个。拗音、促音、长音会在场景与词汇练习中继续出现。'),
            ],
          ),
        ),
      ),
    );
  }
}

class KeigoPage extends StatelessWidget {
  final ContentRepository repo;
  const KeigoPage({super.key, required this.repo});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('敬语与语体参考')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
            children: [
              const NoticeBanner('先分清“谁做动作、动作朝向谁、对谁说”，再选择尊敬語、謙譲語或丁寧語。语体不是越礼貌越好。'),
              const SectionHeader('五类敬语'),
              ...repo.keigoCategories.map((c) => Container(
                    margin: const EdgeInsets.only(bottom: 9),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: kTeal)),
                        const SizedBox(height: 5),
                        Text(c.role, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
                        const SizedBox(height: 6),
                        Text('例：${c.examples}', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(c.note, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  )),
              const SectionHeader('常用动词对照'),
              ...repo.verbs.map((v) => Container(
                    margin: const EdgeInsets.only(bottom: 9),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(v.verb, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        _row(theme, '尊敬語', v.respect),
                        _row(theme, '謙譲語Ⅰ', v.humble1),
                        _row(theme, '謙譲語Ⅱ（丁重語）', v.humble2),
                        _row(theme, '丁寧体', v.teinei),
                        _row(theme, '普通体/くだけた', v.plain),
                        const SizedBox(height: 6),
                        Text(v.note, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.4)),
                      ],
                    ),
                  )),
              const SectionHeader('构词规则'),
              ...repo.formRules.map((r) => Container(
                    margin: const EdgeInsets.only(bottom: 9),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: kAmber.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.pattern, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text('${r.function} · ${r.example}', style: theme.textTheme.bodyMedium),
                        const SizedBox(height: 4),
                        Text(r.note, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  )),
              const NoticeBanner('参考《敬語の指針》（文化厅，2007）的五分类。没有特殊敬语动词时可用规则形，但要避免二重敬语、机械加「お/ご」，以及对外抬高自方人员。本页为学习提示，正式内容需日语教师审校。', warn: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, height: 1.4))),
        ],
      ),
    );
  }
}
