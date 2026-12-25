// 多轮情景对话：列表与角色对话练习
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../common.dart';
import '../models.dart';
import '../pronunciation.dart';
import '../speech_service.dart';

class DialogueListPage extends StatelessWidget {
  final ContentRepository repo;
  final AppState state;
  const DialogueListPage({super.key, required this.repo, required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dialogues = repo.dialogues;
    return Scaffold(
      appBar: AppBar(title: const Text('多轮情景对话')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('一轮一轮回应，而不是背一句就走', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text('已练 ${state.completedDialogueCount}/${dialogues.length} 个对话',
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  Pill('${dialogues.length} 个情景', icon: Icons.forum_rounded),
                ],
              ),
              const SizedBox(height: 12),
              const NoticeBanner(
                '选错时先看反馈再重试，直到说出适合当前对象和场合的回应。礼貌路线与普通/随意路线分开练；中文可以随时隐藏，做无字幕挑战。',
              ),
              const SectionHeader('选择对话'),
              ...dialogues.map((d) {
                final done = state.isDialogueDone(d.id);
                final domainName = repo.domainById(d.domainId)?.name ?? '综合';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => DialoguePlayerPage(dialogue: d, state: state),
                    )),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: done ? kTeal.withValues(alpha: 0.55) : theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(color: (done ? kTeal : kAmber).withValues(alpha: 0.11), borderRadius: BorderRadius.circular(12)),
                            child: Icon(done ? Icons.check_rounded : Icons.chat_bubble_outline_rounded, color: done ? kTeal : kAmber, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Pill(d.level, color: levelColor(d.level)),
                                    const SizedBox(width: 8),
                                    Flexible(child: Text(d.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800))),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text('$domainName · ${d.style} · ${d.turns.length} 轮',
                                    style: theme.textTheme.bodySmall?.copyWith(color: kTeal)),
                                const SizedBox(height: 3),
                                Text(d.scene, maxLines: 2, overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(done ? Icons.refresh_rounded : Icons.chevron_right_rounded, color: done ? kTeal : theme.colorScheme.outline),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 10),
              const NoticeBanner('对话为 AI 样稿，尚未经过日语母语逐条审校；正式发布前需要教师/母语编辑复核敬语、语境和可接受回答。', warn: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatMessage {
  final String speaker, jp, cn;
  final bool learner;
  _ChatMessage({required this.speaker, required this.jp, required this.cn, required this.learner});
}

class DialoguePlayerPage extends StatefulWidget {
  final Dialogue dialogue;
  final AppState state;
  const DialoguePlayerPage({super.key, required this.dialogue, required this.state});

  @override
  State<DialoguePlayerPage> createState() => _DialoguePlayerPageState();
}

class _DialoguePlayerPageState extends State<DialoguePlayerPage> {
  int index = 0;
  bool finished = false;
  bool hideCn = false;
  int mistakes = 0;
  String? feedback;
  int? wrongChoice;
  bool freeMode = false;
  bool freeMistakeCounted = false;
  double? freeSimilarity;
  final TextEditingController freeController = TextEditingController();
  final List<_ChatMessage> messages = [];
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _reset();
  }

  @override
  void dispose() {
    scrollController.dispose();
    freeController.dispose();
    super.dispose();
  }

  Dialogue get d => widget.dialogue;

  void _reset() {
    index = 0;
    finished = false;
    mistakes = 0;
    feedback = null;
    wrongChoice = null;
    freeMistakeCounted = false;
    freeSimilarity = null;
    freeController.clear();
    messages.clear();
    if (d.turns.isNotEmpty) {
      final t = d.turns.first;
      messages.add(_ChatMessage(speaker: t.speaker, jp: t.jp, cn: t.cn, learner: false));
    }
    if (d.turns.isEmpty) finished = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakCurrent());
  }

  Future<void> _speakCurrent() async {
    if (d.turns.isEmpty || finished) return;
    if (!widget.state.settings.ttsEnabled) return;
    await SpeechService.instance.speak(d.turns[index].jp);
  }

  Future<void> _speak(String text) async {
    final ok = await SpeechService.instance.speak(text);
    if (!ok && mounted) showSnack(context, '系统日语语音不可用。');
  }

  void _choose(DialogueChoice choice, int i) {
    if (finished) return;
    if (!choice.correct) {
      setState(() {
        mistakes++;
        feedback = choice.feedback;
        wrongChoice = i;
      });
      return;
    }
    _advanceWith(choice.text, choice.cn);
  }

  void _advanceWith(String learnerText, String learnerCn) {
    setState(() {
      feedback = null;
      wrongChoice = null;
      freeSimilarity = null;
      freeMistakeCounted = false;
      freeController.clear();
      messages.add(_ChatMessage(speaker: '你', jp: learnerText, cn: learnerCn, learner: true));
      if (index + 1 >= d.turns.length) {
        finished = true;
      } else {
        index++;
        final next = d.turns[index];
        messages.add(_ChatMessage(speaker: next.speaker, jp: next.jp, cn: next.cn, learner: false));
      }
    });
    if (finished) {
      widget.state.completeDialogue(d.id);
    } else {
      _speakCurrent();
    }
    _scrollToBottom();
  }

  void _submitFree() {
    if (finished || !freeMode) return;
    final input = freeController.text.trim();
    if (input.isEmpty) {
      showSnack(context, '请先输入你的日语回应。');
      return;
    }
    final turn = d.turns[index];
    final best = turn.choices.firstWhere((c) => c.correct);
    final similarity = textSimilarity(best.text, input);
    if (similarity >= 0.85) {
      _advanceWith(input, best.cn);
      return;
    }
    setState(() {
      if (!freeMistakeCounted) {
        mistakes++;
        freeMistakeCounted = true;
      }
      freeSimilarity = similarity;
      feedback = '参考表达：${best.text}\n字面相似度：${(similarity * 100).round()}%。系统只做字面比对，不判断语义等价；可修改后重试，或选择“不会，看参考并继续”。';
    });
  }

  void _skipFree() {
    if (finished || !freeMode) return;
    final turn = d.turns[index];
    final best = turn.choices.firstWhere((c) => c.correct);
    if (!freeMistakeCounted) {
      mistakes++;
      freeMistakeCounted = true;
    }
    _advanceWith(best.text, best.cn);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scrollController.hasClients) return;
      scrollController.animateTo(scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final turn = finished ? null : d.turns[index];
    return Scaffold(
      appBar: AppBar(
        title: Text(d.title),
        actions: [
          IconButton(
            tooltip: freeMode ? '切换到选择模式' : '切换到自由回答模式',
            onPressed: () => setState(() {
              freeMode = !freeMode;
              _reset();
            }),
            icon: Icon(freeMode ? Icons.list_alt_rounded : Icons.keyboard_alt_outlined),
          ),
          IconButton(
            tooltip: hideCn ? '显示中文' : '隐藏中文',
            onPressed: () => setState(() => hideCn = !hideCn),
            icon: Icon(hideCn ? Icons.g_translate_rounded : Icons.translate_rounded),
          ),
          IconButton(
            tooltip: '重新开始',
            onPressed: () => setState(_reset),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Pill(d.style.contains('普通') ? '普通/随意路线' : '礼貌/敬语路线',
                            color: d.style.contains('普通') ? kAmber : kTeal,
                            icon: d.style.contains('普通') ? Icons.chat_bubble_outline_rounded : Icons.workspace_premium_rounded),
                        Pill(d.style, color: d.style.contains('普通') ? kTeal : kAmber),
                        Pill(finished ? '已完成' : '第 ${index + 1}/${d.turns.length} 轮', color: theme.colorScheme.onSurfaceVariant),
                        Pill(freeMode ? '自由回答' : '选择回应', color: freeMode ? kAmber : kTeal, icon: freeMode ? Icons.keyboard_alt_outlined : Icons.touch_app_outlined),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(d.scene, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.45)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: messages.length,
                  itemBuilder: (context, i) => _bubble(context, theme, messages[i], i == messages.length - 1),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, -4))],
                ),
                padding: EdgeInsets.fromLTRB(16, 14, 16, 14 + MediaQuery.of(context).padding.bottom),
                child: finished ? _completion(context, theme) : (freeMode ? _freeInput(context, theme) : _choices(context, theme, turn!)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bubble(BuildContext context, ThemeData theme, _ChatMessage m, bool isLast) {
    final bg = m.learner ? kTeal.withValues(alpha: 0.12) : theme.colorScheme.surface;
    final border = m.learner ? kTeal.withValues(alpha: 0.35) : theme.colorScheme.outlineVariant.withValues(alpha: 0.8);
    return Align(
      alignment: m.learner ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 620),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(m.speaker, style: theme.textTheme.labelSmall?.copyWith(color: m.learner ? kTeal : kAmber, fontWeight: FontWeight.w800)),
                if (!m.learner) ...[
                  const SizedBox(width: 3),
                  IconButton(
                    tooltip: '播放',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                    onPressed: () => _speak(m.jp),
                    icon: const Icon(Icons.volume_up_rounded, size: 17, color: kAmber),
                  ),
                ] else if (!m.learner || isLast)
                  const SizedBox(width: 0),
              ],
            ),
            const SizedBox(height: 4),
            Text(m.jp, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.5)),
            if (!hideCn) ...[
              const SizedBox(height: 3),
              Text(m.cn, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.4)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _choices(BuildContext context, ThemeData theme, DialogueTurn turn) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('你的回应', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(width: 8),
            Text('选最符合当前关系与场合的一句', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
        const SizedBox(height: 8),
        ...List.generate(turn.choices.length, (i) {
          final c = turn.choices[i];
          final isWrong = wrongChoice == i;
          return Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: InkWell(
              borderRadius: BorderRadius.circular(13),
              onTap: () => _choose(c, i),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                decoration: BoxDecoration(
                  color: isWrong ? theme.colorScheme.error.withValues(alpha: 0.08) : theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: isWrong ? theme.colorScheme.error : theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.4)),
                    if (!hideCn) ...[
                      const SizedBox(height: 2),
                      Text(c.cn, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),
        if (feedback != null) ...[
          const SizedBox(height: 2),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(color: kAmber.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline_rounded, size: 18, color: kAmber),
                const SizedBox(width: 7),
                Expanded(child: Text(feedback!, style: theme.textTheme.bodySmall?.copyWith(height: 1.45))),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _freeInput(BuildContext context, ThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('自由回答（参考比对）', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            const Spacer(),
            Text('不是语义评分', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
        const SizedBox(height: 4),
        Text('请尽量用参考表达作答；系统只做字面相似度比对，不判断语义等价。',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.4)),
        const SizedBox(height: 8),
        TextField(
          controller: freeController,
          enabled: true,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.done,
          onChanged: (_) {
            if (feedback != null) setState(() => feedback = null);
          },
          onSubmitted: (_) => _submitFree(),
          decoration: const InputDecoration(
            hintText: '输入你的日语回应…',
            contentPadding: EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            isDense: true,
          ),
        ),
        if (feedback != null) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(color: kAmber.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline_rounded, size: 18, color: kAmber),
                const SizedBox(width: 7),
                Expanded(child: Text(feedback!, style: theme.textTheme.bodySmall?.copyWith(height: 1.45))),
              ],
            ),
          ),
        ],
        const SizedBox(height: 8),
        Row(
          children: [
            TextButton.icon(
              onPressed: _skipFree,
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: const Text('不会，看参考并继续'),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: _submitFree,
              icon: const Icon(Icons.send_rounded, size: 18),
              label: const Text('提交回答'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _completion(BuildContext context, ThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Icon(Icons.celebration_rounded, color: kTeal, size: 26),
            const SizedBox(width: 8),
            Expanded(
              child: Text('对话完成 · ${d.turns.length} 轮', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            ),
            Pill(mistakes == 0 ? '一次答对' : '提示 $mistakes 次', color: mistakes == 0 ? kTeal : kAmber),
          ],
        ),
        const SizedBox(height: 8),
        const NoticeBanner('遮住中文再做一次无字幕挑战；也可以回到场景库，对比相同功能的礼貌/随意路线。'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => setState(_reset),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('再练一次'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('返回列表'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
