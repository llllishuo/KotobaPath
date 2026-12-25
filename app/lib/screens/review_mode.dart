// 应用内内容审校：逐条标记待审/通过/需修改，填写意见并导出 JSON
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../app_state.dart';
import '../common.dart';
import '../models.dart';

class ReviewModePage extends StatefulWidget {
  final ContentRepository repo;
  final AppState state;
  const ReviewModePage({super.key, required this.repo, required this.state});

  @override
  State<ReviewModePage> createState() => _ReviewModePageState();
}

class _ReviewModePageState extends State<ReviewModePage> {
  final TextEditingController reviewer = TextEditingController();
  String filter = 'all';

  @override
  void initState() {
    super.initState();
    reviewer.text = widget.state.settings.reviewerName;
  }

  @override
  void dispose() {
    reviewer.dispose();
    super.dispose();
  }

  String _label(String status) {
    switch (status) {
      case 'approved':
        return '通过';
      case 'needs-change':
        return '需修改';
      default:
        return '待审';
    }
  }

  Color _color(String status) {
    switch (status) {
      case 'approved':
        return kTeal;
      case 'needs-change':
        return const Color(0xFFC62828);
      default:
        return kAmber;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sceneCount = widget.repo.scenes.length;
    final dialogueCount = widget.repo.dialogues.length;
    final wordCount = widget.repo.words.length;
    final filteredScenes = widget.repo.scenes.where((s) => filter == 'all' || widget.state.reviewStatusOf(s.id) == filter).toList();
    final filteredDialogues = widget.repo.dialogues.where((d) => filter == 'all' || widget.state.reviewStatusOf(d.id) == filter).toList();
    final filteredWords = widget.repo.words.where((w) => filter == 'all' || widget.state.reviewStatusOf(w.id) == filter).toList();
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('内容审校（本地）'),
          actions: [
            IconButton(
              tooltip: '导出审校 JSON',
              onPressed: _exportReview,
              icon: const Icon(Icons.file_upload_outlined),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: reviewer,
                        onChanged: (v) => widget.state.updateSettings((s) => s.reviewerName = v),
                        decoration: const InputDecoration(
                          labelText: '审校人（可选）',
                          hintText: '姓名或代号',
                          prefixIcon: Icon(Icons.badge_outlined),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: _stat(theme, '待审 ${widget.state.reviewCount('pending')}', kAmber)),
                          const SizedBox(width: 6),
                          Expanded(child: _stat(theme, '通过 ${widget.state.reviewCount('approved')}', kTeal)),
                          const SizedBox(width: 6),
                          Expanded(child: _stat(theme, '需修改 ${widget.state.reviewCount('needs-change')}', const Color(0xFFC62828))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _filterChip('all', '全部'),
                            _filterChip('pending', '待审'),
                            _filterChip('approved', '通过'),
                            _filterChip('needs-change', '需修改'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                TabBar(
                  labelColor: kTeal,
                  unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                  tabs: [
                    Tab(text: '场景 $sceneCount'),
                    Tab(text: '对话 $dialogueCount'),
                    Tab(text: '词汇 $wordCount'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _sceneList(theme, filteredScenes),
                      _dialogueList(theme, filteredDialogues),
                      _wordList(theme, filteredWords),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(ThemeData theme, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.09), borderRadius: BorderRadius.circular(10)),
      alignment: Alignment.center,
      child: Text(text, style: theme.textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w700)),
    );
  }

  Widget _filterChip(String value, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: filter == value,
        onSelected: (_) => setState(() => filter = value),
      ),
    );
  }

  Widget _sceneList(ThemeData theme, List<Scene> scenes) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
      itemCount: scenes.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: NoticeBanner(
              '审校记录只保存在本机，不会自动上传，也不会改变 AI 样稿的正式状态。审校完成后请导出 JSON，交给开发者复核并更新内容；未经日语母语实际审核的内容继续保持待审。',
              warn: true,
            ),
          );
        }
        final s = scenes[i - 1];
        final status = widget.state.reviewStatusOf(s.id);
        final comment = widget.state.reviewComments[s.id] ?? '';
        return _reviewCard(
          key: s.id,
          theme: theme,
          title: '${s.domainName} · ${s.title}',
          subtitle: '${s.level} · 礼貌：${s.formal.jp}\n随意：${s.casual.jp}',
          status: status,
          comment: comment,
          onTap: () => _editDecision(
            id: s.id,
            title: '${s.domainName} · ${s.title}',
            reference: '【礼貌路线】${s.formal.context}\n${s.formal.jp}\n${s.formal.cn}\n\n【随意路线】${s.casual.context}\n${s.casual.jp}\n${s.casual.cn}\n\n【教学提示】${s.note}',
          ),
        );
      },
    );
  }

  Widget _dialogueList(ThemeData theme, List<Dialogue> dialogues) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
      itemCount: dialogues.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: NoticeBanner(
              '审校对话时请重点检查：敬语方向、关系与场合、语气是否自然、错误反馈是否正确、是否存在同样自然却被标为错误的选择。',
              warn: true,
            ),
          );
        }
        final d = dialogues[i - 1];
        final status = widget.state.reviewStatusOf(d.id);
        final comment = widget.state.reviewComments[d.id] ?? '';
        return _reviewCard(
          key: d.id,
          theme: theme,
          title: '${d.title} · ${d.style}',
          subtitle: '${d.level} · ${d.turns.length} 轮\n${d.turns.first.speaker}：${d.turns.first.jp}',
          status: status,
          comment: comment,
          onTap: () => _editDecision(
            id: d.id,
            title: '${d.title} · ${d.style}',
            reference: d.turns.map((t) => '${t.speaker}：${t.jp}\n${t.cn}').join('\n\n'),
          ),
        );
      },
    );
  }

  Widget _wordList(ThemeData theme, List<WordItem> words) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
      itemCount: words.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: NoticeBanner(
              '审校词汇时请检查：汉字写法、假名读音、中文释义、领域语境，以及是否存在多义、误译或读音不准确。',
              warn: true,
            ),
          );
        }
        final w = words[i - 1];
        final domainName = widget.repo.domainById(w.domainId)?.name ?? w.domainId;
        final status = widget.state.reviewStatusOf(w.id);
        final comment = widget.state.reviewComments[w.id] ?? '';
        return _reviewCard(
          key: w.id,
          theme: theme,
          title: '${w.kanji}（${w.kana}）',
          subtitle: '$domainName · ${w.cn}',
          status: status,
          comment: comment,
          onTap: () => _editDecision(
            id: w.id,
            title: '${w.kanji}（${w.kana}）',
            reference: '汉字：${w.kanji}\n假名：${w.kana}\n中文：${w.cn}\n领域：$domainName\n\n检查：汉字写法、假名读音、中文释义、领域语境、多义与误译。',
          ),
        );
      },
    );
  }

  Widget _reviewCard({
    required String key,
    required ThemeData theme,
    required String title,
    required String subtitle,
    required String status,
    required String comment,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _color(status).withValues(alpha: 0.35)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(subtitle, maxLines: 3, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.4)),
                    if (comment.trim().isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text('意见：${comment.trim()}', maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(color: _color('needs-change'))),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Pill(_label(status), color: _color(status)),
              const SizedBox(width: 4),
              Icon(Icons.edit_outlined, size: 16, color: theme.colorScheme.outline),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editDecision({required String id, required String title, required String reference}) async {
    var status = widget.state.reviewStatusOf(id);
    final commentController = TextEditingController(text: widget.state.reviewComments[id] ?? '');
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('审校 · $title'),
              content: SizedBox(
                width: 620,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const NoticeBanner('请在完成日语审校后再选择“通过”或“需修改”，并在意见中写明具体问题与建议说法。', warn: true),
                      const SizedBox(height: 10),
                      Text(reference, style: const TextStyle(fontSize: 14, height: 1.45)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(label: const Text('待审'), selected: status == 'pending', onSelected: (_) => setDialogState(() => status = 'pending')),
                          ChoiceChip(label: const Text('通过'), selected: status == 'approved', onSelected: (_) => setDialogState(() => status = 'approved')),
                          ChoiceChip(label: const Text('需修改'), selected: status == 'needs-change', onSelected: (_) => setDialogState(() => status = 'needs-change')),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: commentController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: '审校意见',
                          hintText: '具体问题、依据与建议替换说法',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('取消')),
                FilledButton(
                  onPressed: () {
                    widget.state.setReviewDecision(id, status, commentController.text);
                    Navigator.of(dialogContext).pop();
                    setState(() {});
                  },
                  child: const Text('保存审校决定'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _exportReview() async {
    final text = widget.state.exportReviewText();
    String? path;
    try {
      final dir = await getApplicationSupportDirectory();
      final file = File('${dir.path}${Platform.pathSeparator}kotobapath_review.json');
      await file.writeAsString(text);
      path = file.path;
    } catch (_) {}
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('导出审校结果'),
          content: SizedBox(
            width: 640,
            height: 380,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (path != null)
                  SelectableText('已写入本机：$path', style: const TextStyle(fontSize: 11, color: kTeal)),
                const SizedBox(height: 6),
                Expanded(
                  child: SingleChildScrollView(
                    child: SelectableText(text, style: const TextStyle(fontFamily: 'monospace', fontSize: 11, height: 1.4)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: text));
                if (dialogContext.mounted) showSnack(dialogContext, '已复制审校 JSON。');
              },
              child: const Text('复制 JSON'),
            ),
            FilledButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('关闭')),
          ],
        );
      },
    );
  }
}
