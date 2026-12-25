// 场景库：38 领域、场景详情、语体对照
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../common.dart';
import '../exercises.dart';
import '../models.dart';
import '../speech_service.dart';
import 'dialogues.dart';
import 'practice_session.dart';
import 'shadowing.dart';

class LibraryPage extends StatefulWidget {
  final ContentRepository repo;
  final AppState state;
  final ExerciseFactory factory;
  const LibraryPage({super.key, required this.repo, required this.state, required this.factory});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final TextEditingController query = TextEditingController();
  String group = '全部';

  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = query.text.trim();
    final groups = ['全部', ...widget.repo.groups];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1160),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
          children: [
            Text('场景库', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('${widget.repo.domains.length} 个领域 · ${widget.repo.scenes.length} 个场景单元 · 敬语与随意体双路线',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 14),
            TextField(
              controller: query,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: '搜索场景、日语或中文，例如：外带 / お願いします / 拒绝',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: q.isEmpty
                    ? null
                    : IconButton(
                        tooltip: '清空',
                        onPressed: () {
                          query.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: groups.map((g) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(g),
                      selected: group == g,
                      onSelected: (_) => setState(() => group = g),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            if (q.isEmpty) ...[
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => DialogueListPage(repo: widget.repo, state: widget.state),
                )),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [kTeal.withValues(alpha: 0.12), kAmber.withValues(alpha: 0.09)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: kTeal.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: kTeal.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(13)),
                        child: const Icon(Icons.forum_rounded, color: kTeal, size: 23),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('多轮情景对话', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                            const SizedBox(height: 3),
                            Text('${widget.repo.dialogues.length} 个情景 · 一轮一轮回应，错了先看反馈再重试',
                                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (q.isNotEmpty)
              ..._buildSearchResults(context, theme, q)
            else
              ..._buildDomains(context, theme),
            const SizedBox(height: 18),
            const NoticeBanner(
              '语体路线说明：礼貌路线包含敬语/丁寧体，随意路线包含普通体/タメ口。不是所有场合都适合随意体；请先看场景中的对象与场合。',
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSearchResults(BuildContext context, ThemeData theme, String q) {
    final results = widget.repo.scenes.where((s) {
      return s.title.contains(q) ||
          s.domainName.contains(q) ||
          s.formal.jp.contains(q) ||
          s.formal.cn.contains(q) ||
          s.casual.jp.contains(q) ||
          s.casual.cn.contains(q);
    }).toList();
    if (results.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.only(top: 40),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.search_off_rounded, size: 42, color: theme.colorScheme.outline),
                const SizedBox(height: 10),
                Text('没有找到「$q」', style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('试试搜索中文功能、日语短句或领域名称。', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ];
    }
    return [
      SectionHeader('搜索结果 · ${results.length}'),
      ...results.map((s) => SceneTile(scene: s, repo: widget.repo, state: widget.state, factory: widget.factory)),
    ];
  }

  List<Widget> _buildDomains(BuildContext context, ThemeData theme) {
    final out = <Widget>[];
    for (final g in widget.repo.groups) {
      if (group != '全部' && group != g) continue;
      final domains = widget.repo.domains.where((d) => d.group == g).toList();
      out.add(SectionHeader(g, trailing: '${domains.length} 个领域'));
      out.add(LayoutBuilder(
        builder: (context, constraints) {
          final count = constraints.maxWidth >= 980
              ? 4
              : constraints.maxWidth >= 640
                  ? 3
                  : 2;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: domains.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: count,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: count >= 4 ? 1.45 : 1.35,
            ),
            itemBuilder: (context, i) => _domainCard(context, theme, domains[i]),
          );
        },
      ));
    }
    if (group == '全部' || group == '功能实验室') {
      out.add(const SectionHeader('跨领域功能', trailing: '10 个场景'));
      final pseudo = Domain(
        id: 'f01',
        name: '综合功能',
        group: '功能实验室',
        icon: 'functions',
        tip: '请求、拒绝、道歉、感谢、邀请、确认、许可、抱怨、协商、紧急求助：同一功能在多个领域反复使用。',
        sceneCount: 10,
      );
      out.add(_domainCard(context, theme, pseudo));
    }
    return out;
  }

  Widget _domainCard(BuildContext context, ThemeData theme, Domain d) {
    final isFunc = d.id == 'f01';
    final count = isFunc ? widget.repo.scenes.where((s) => s.domainId == 'f01').length : d.sceneCount;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => DomainDetailPage(domain: d, repo: widget.repo, state: widget.state, factory: widget.factory),
      )),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(color: kTeal.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(11)),
                  child: Icon(iconForDomain(d.icon), color: kTeal, size: 20),
                ),
                const Spacer(),
                Playcount(text: '$count 场景'),
              ],
            ),
            const Spacer(),
            Text(d.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(d.tip, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontSize: 11, height: 1.35)),
          ],
        ),
      ),
    );
  }
}

class Playcount extends StatelessWidget {
  final String text;
  const Playcount({super.key, required this.text});
  @override
  Widget build(BuildContext context) {
    return Text(text, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant));
  }
}

class SceneTile extends StatelessWidget {
  final Scene scene;
  final ContentRepository repo;
  final AppState state;
  final ExerciseFactory factory;
  const SceneTile({super.key, required this.scene, required this.repo, required this.state, required this.factory});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fav = state.isFavorite(scene.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => SceneDetailPage(scene: scene, repo: repo, state: state, factory: factory),
        )),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Pill(scene.level, color: levelColor(scene.level)),
                        const SizedBox(width: 8),
                        Flexible(child: Text(scene.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800))),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(scene.formal.jp, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                    Text(scene.formal.cn, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 3),
                    Text(scene.casual.jp, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: 19, color: fav ? Colors.redAccent : theme.colorScheme.outline),
                  const SizedBox(height: 8),
                  Icon(Icons.chevron_right_rounded, color: theme.colorScheme.outline),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DomainDetailPage extends StatelessWidget {
  final Domain domain;
  final ContentRepository repo;
  final AppState state;
  final ExerciseFactory factory;
  const DomainDetailPage({super.key, required this.domain, required this.repo, required this.state, required this.factory});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scenes = repo.scenesOf(domain.id);
    final words = repo.wordsOf(domain.id);
    return Scaffold(
      appBar: AppBar(title: Text(domain.name)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: kTeal.withValues(alpha: 0.11), borderRadius: BorderRadius.circular(14)),
                    child: Icon(iconForDomain(domain.icon), color: kTeal, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(domain.group, style: theme.textTheme.labelMedium?.copyWith(color: kTeal)),
                        Text('${scenes.length} 个场景单元', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              NoticeBanner('学这个领域时要注意：${domain.tip}'),
              const SectionHeader('场景单元'),
              ...scenes.map((s) => SceneTile(scene: s, repo: repo, state: state, factory: factory)),
              if (words.isNotEmpty) ...[
                const SectionHeader('本领域词汇'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: words.map((w) => InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _speak(context, w.kana),
                    child: Container(
                      width: 150,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(w.kanji, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          Text(w.kana, style: theme.textTheme.bodySmall?.copyWith(color: kTeal)),
                          Text(w.cn, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  )).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _speak(BuildContext context, String text) async {
    final ok = await SpeechService.instance.speak(text);
    if (!ok && context.mounted) showSnack(context, '系统日语语音不可用。');
  }
}

class SceneDetailPage extends StatefulWidget {
  final Scene scene;
  final ContentRepository repo;
  final AppState state;
  final ExerciseFactory factory;
  const SceneDetailPage({super.key, required this.scene, required this.repo, required this.state, required this.factory});

  @override
  State<SceneDetailPage> createState() => _SceneDetailPageState();
}

class _SceneDetailPageState extends State<SceneDetailPage> {
  Future<void> _speak(String text) async {
    final ok = await SpeechService.instance.speak(text);
    if (!ok && mounted) showSnack(context, '系统日语语音不可用，请检查系统是否安装了日语语音包。');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = widget.scene;
    final fav = widget.state.isFavorite(s.id);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.title),
        actions: [
          IconButton(
            tooltip: fav ? '取消收藏' : '收藏场景',
            onPressed: () {
              widget.state.toggleFavorite(s.id);
              setState(() {});
            },
            icon: Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: fav ? Colors.redAccent : null),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
            children: [
              Row(
                children: [
                  Pill(s.level, color: levelColor(s.level)),
                  const SizedBox(width: 8),
                  Pill(s.domainName),
                  const Spacer(),
                  Text(s.id, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline)),
                ],
              ),
              const SizedBox(height: 12),
              Text(s.title, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('同一场景，看出对象、场合和语体的变化。先比一比，再开始练习。',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 14),
              _variantCard(context, theme, s.formal, kTeal, Icons.workspace_premium_rounded),
              const SizedBox(height: 10),
              _variantCard(context, theme, s.casual, kAmber, Icons.chat_bubble_outline_rounded),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.lightbulb_outline_rounded, size: 18, color: kAmber),
                        const SizedBox(width: 6),
                        Text('为什么这样说', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(s.note, style: theme.textTheme.bodyMedium?.copyWith(height: 1.55)),
                    const SizedBox(height: 8),
                    Text('提示：同一意思不代表任何对象都能照搬；先确认关系与场合，再选择语体。',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.45)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  final ex = widget.factory.sceneSession(s);
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => PracticeSessionPage(title: '${s.title} · 练习', exercises: ex, state: widget.state),
                  ));
                },
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('开始本场景练习'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  final ex = [
                    widget.factory.listening(s, s.formal, s.politeKey),
                    widget.factory.listening(s, s.casual, s.casualKey),
                  ];
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => PracticeSessionPage(title: '${s.title} · 听辨', exercises: ex, state: widget.state),
                  ));
                },
                icon: const Icon(Icons.headphones_rounded),
                label: const Text('只听这两句'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  final ex = [
                    widget.factory.dictation(s, s.formal, s.politeKey),
                    widget.factory.dictation(s, s.casual, s.casualKey),
                  ];
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => PracticeSessionPage(title: '${s.title} · 听写', exercises: ex, state: widget.state),
                  ));
                },
                icon: const Icon(Icons.keyboard_alt_outlined),
                label: const Text('听写这两句'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ShadowingPage(repo: widget.repo, state: widget.state, initialScene: s, initialFormal: true),
                )),
                icon: const Icon(Icons.mic_rounded),
                label: const Text('跟读本场景'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
              ),
              const SizedBox(height: 14),
              const NoticeBanner('场景内容为 AI 样稿，尚未经过日语母语审校；尤其是敬语、方言、医疗、法律和灾害表达，正式发布前需逐条复核。', warn: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _variantCard(BuildContext context, ThemeData theme, SceneVariant v, Color accent, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: accent),
              const SizedBox(width: 6),
              Text(v.label, style: theme.textTheme.titleSmall?.copyWith(color: accent, fontWeight: FontWeight.w800)),
              const SizedBox(width: 8),
              Expanded(child: Text(v.style, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
              IconButton(
                tooltip: '播放',
                visualDensity: VisualDensity.compact,
                onPressed: () => _speak(v.jp),
                icon: Icon(Icons.volume_up_rounded, color: accent),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(v.context, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 10),
          Text(v.jp, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.5)),
          const SizedBox(height: 6),
          Text(v.cn, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
