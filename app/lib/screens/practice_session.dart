// 答题会话：选择/输入、反馈解释、完成统计
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../common.dart';
import '../exercises.dart';
import '../speech_service.dart';

class PracticeSessionPage extends StatefulWidget {
  final String title;
  final List<Exercise> exercises;
  final AppState state;
  final String? taskId;
  const PracticeSessionPage({
    super.key,
    required this.title,
    required this.exercises,
    required this.state,
    this.taskId,
  });

  @override
  State<PracticeSessionPage> createState() => _PracticeSessionPageState();
}

class _PracticeSessionPageState extends State<PracticeSessionPage> {
  int index = 0;
  int? selected;
  final TextEditingController controller = TextEditingController();
  bool submitted = false;
  bool correct = false;
  bool showHint = false;
  bool showListenText = false;
  bool finished = false;
  final List<Map<String, dynamic>> results = [];

  Exercise get current => widget.exercises[index];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoSpeak());
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  bool get _isListening => current.kind == ExerciseKind.listening;

  bool get _isDictation => current.kind == ExerciseKind.dictation;

  bool get _isAudioPrompt => _isListening || _isDictation;

  bool get _canSubmit {
    if (submitted) return true;
    if (current.isInput) return controller.text.trim().isNotEmpty;
    return selected != null;
  }

  Future<void> _autoSpeak() async {
    if (widget.exercises.isEmpty) return;
    if (!widget.state.settings.ttsEnabled) {
      if (_isAudioPrompt && !showListenText) {
        setState(() => showListenText = true);
      }
      return;
    }
    if (current.audioText == null) return;
    if (current.kind == ExerciseKind.listening ||
        current.kind == ExerciseKind.dictation ||
        current.kind == ExerciseKind.kanaToRomaji ||
        current.kind == ExerciseKind.romajiToKana) {
      await SpeechService.instance.speak(current.audioText!);
    }
  }

  void _submit() {
    if (submitted) return;
    if (!_canSubmit) {
      showSnack(context, '请先选择一个答案或填写内容');
      return;
    }
    final ok = checkExercise(current, selectedIndex: selected, text: controller.text);
    widget.state.recordAnswer(current.trackingKey, ok);
    setState(() {
      submitted = true;
      correct = ok;
      results.add({
        'prompt': current.prompt,
        'answer': current.answer,
        'ok': ok,
      });
    });
  }

  void _next() {
    if (index + 1 >= widget.exercises.length) {
      if (widget.taskId != null) widget.state.markTaskDone(widget.taskId!);
      setState(() => finished = true);
      return;
    }
    setState(() {
      index++;
      selected = null;
      controller.clear();
      submitted = false;
      correct = false;
      showHint = false;
      showListenText = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoSpeak());
  }

  String _kindLabel(ExerciseKind k) {
    switch (k) {
      case ExerciseKind.registerChoice:
        return '场景语体判断';
      case ExerciseKind.meaningChoice:
        return '语义理解';
      case ExerciseKind.recall:
        return '主动回忆 · 键盘输入';
      case ExerciseKind.listening:
        return '听音辨义';
      case ExerciseKind.dictation:
        return '整句听写 · 键盘输入';
      case ExerciseKind.kanaToRomaji:
        return '假名 → 读音';
      case ExerciseKind.romajiToKana:
        return '读音 → 假名';
      case ExerciseKind.wordMeaning:
        return '单词词义';
      case ExerciseKind.wordTyping:
        return '单词假名输入';
      case ExerciseKind.reviewChoice:
        return '复习';
      case ExerciseKind.reviewRecall:
        return '复习回忆';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (widget.exercises.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: const Center(child: Text('暂无可用练习')),
      );
    }
    if (finished) return _buildSummary(context, theme);
    final e = current;
    final progress = (index + (submitted ? 1 : 0)) / widget.exercises.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          Center(child: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Text('${index + 1} / ${widget.exercises.length}',
                style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          )),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            children: [
              LinearProgressIndicator(value: progress, minHeight: 4, backgroundColor: theme.colorScheme.surfaceContainerHighest),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  children: [
                    Row(
                      children: [
                        Pill(_kindLabel(e.kind), icon: Icons.edit_note_rounded),
                        const Spacer(),
                        if (e.audioText != null)
                          IconButton(
                            tooltip: '播放日语',
                            onPressed: () async {
                              final ok = await SpeechService.instance.speak(e.audioText!);
                              if (!ok && context.mounted) {
                                showSnack(context, '系统日语语音不可用；可查看提示或原文继续。');
                              }
                            },
                            icon: const Icon(Icons.volume_up_rounded),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (e.context != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: kTeal.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.people_alt_outlined, size: 17, color: kTeal),
                            const SizedBox(width: 8),
                            Expanded(child: Text(e.context!, style: theme.textTheme.bodySmall?.copyWith(height: 1.4))),
                          ],
                        ),
                      ),
                    const SizedBox(height: 20),
                    if (e.kind == ExerciseKind.listening)
                      _buildListeningPrompt(context, theme, e)
                    else if (e.kind == ExerciseKind.dictation)
                      _buildDictationPrompt(context, theme, e)
                    else ...[
                      Text(e.prompt, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, height: 1.35)),
                      if (e.jp != null && e.kind != ExerciseKind.meaningChoice && e.kind != ExerciseKind.registerChoice) ...[
                        const SizedBox(height: 14),
                        Center(
                          child: Text(e.jp!, style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ],
                    const SizedBox(height: 18),
                    if (e.isInput)
                      _buildInput(context, theme, e)
                    else
                      _buildOptions(context, theme, e),
                    const SizedBox(height: 12),
                    if (showHint)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: kAmber.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          e.hint ?? '先判断对象、场合和语体，再检查动作方向与句尾。',
                          style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
                        ),
                      ),
                    if (submitted) _buildFeedback(context, theme, e),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: submitted ? null : () => setState(() => showHint = !showHint),
                          icon: const Icon(Icons.lightbulb_outline, size: 18),
                          label: Text(showHint ? '隐藏提示' : '提示'),
                        ),
                        const Spacer(),
                        if (!submitted)
                          FilledButton(
                            onPressed: _canSubmit ? _submit : null,
                            style: FilledButton.styleFrom(minimumSize: const Size(130, 48)),
                            child: const Text('提交'),
                          )
                        else
                          FilledButton.icon(
                            onPressed: _next,
                            style: FilledButton.styleFrom(minimumSize: const Size(130, 48)),
                            icon: Icon(index + 1 >= widget.exercises.length ? Icons.check_rounded : Icons.arrow_forward_rounded),
                            label: Text(index + 1 >= widget.exercises.length ? '查看结果' : '下一题'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListeningPrompt(BuildContext context, ThemeData theme, Exercise e) {
    final canShow = showListenText || !widget.state.settings.ttsEnabled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(e.prompt, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        Center(
          child: InkWell(
            borderRadius: BorderRadius.circular(60),
            onTap: () async {
              final ok = await SpeechService.instance.speak(e.audioText ?? '');
              if (!ok && context.mounted) {
                setState(() => showListenText = true);
                showSnack(context, '系统日语语音不可用，已显示原句。');
              }
            },
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                color: kTeal.withValues(alpha: 0.12),
                shape: BoxShape.circle,
                border: Border.all(color: kTeal.withValues(alpha: 0.35), width: 2),
              ),
              child: const Icon(Icons.volume_up_rounded, size: 48, color: kTeal),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(canShow ? '原句：${e.audioText ?? ''}' : '点击播放；可重复听。',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ),
        if (!canShow)
          Center(
            child: TextButton(
              onPressed: () => setState(() => showListenText = true),
              child: const Text('语音不可用？显示原句按阅读完成'),
            ),
          ),
      ],
    );
  }

  Widget _buildDictationPrompt(BuildContext context, ThemeData theme, Exercise e) {
    final canShow = showListenText || !widget.state.settings.ttsEnabled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(e.prompt, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, height: 1.35)),
        const SizedBox(height: 14),
        Center(
          child: OutlinedButton.icon(
            onPressed: () async {
              final ok = await SpeechService.instance.speak(e.audioText ?? '');
              if (!ok && context.mounted) {
                setState(() => showListenText = true);
                showSnack(context, '系统日语语音不可用，已显示原句；可先抄写再完成听写。');
              }
            },
            icon: const Icon(Icons.volume_up_rounded),
            label: const Text('播放 / 再听一次'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(220, 54)),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            canShow ? '原句（语音不可用时的替代）：${e.audioText ?? ''}' : '只听音频，不显示句子；可重复播放。',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
        if (!canShow)
          Center(
            child: TextButton(
              onPressed: () => setState(() => showListenText = true),
              child: const Text('语音不可用？显示原句按抄写完成'),
            ),
          ),
      ],
    );
  }

  Widget _buildOptions(BuildContext context, ThemeData theme, Exercise e) {
    final isJpOptions = e.kind == ExerciseKind.registerChoice ||
        e.kind == ExerciseKind.romajiToKana ||
        e.kind == ExerciseKind.kanaToRomaji;
    return Column(
      children: List.generate(e.options.length, (i) {
        final text = e.options[i];
        Color? bg;
        Color border = theme.colorScheme.outlineVariant;
        if (submitted) {
          if (i == e.correctIndex) {
            bg = const Color(0xFF2E7D32).withValues(alpha: 0.13);
            border = const Color(0xFF2E7D32);
          } else if (i == selected) {
            bg = theme.colorScheme.error.withValues(alpha: 0.11);
            border = theme.colorScheme.error;
          }
        } else if (i == selected) {
          bg = kTeal.withValues(alpha: 0.10);
          border = kTeal;
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: submitted ? null : () => setState(() => selected = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: bg ?? theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: border, width: selected == i || (submitted && i == e.correctIndex) ? 1.6 : 1),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected == i ? kTeal : theme.colorScheme.surfaceContainerHighest,
                    ),
                    child: Text(
                      String.fromCharCode(65 + i),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected == i ? Colors.white : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      text,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: isJpOptions ? FontWeight.w600 : FontWeight.w500,
                        height: 1.45,
                        fontSize: isJpOptions ? 19 : 16,
                      ),
                    ),
                  ),
                  if (submitted && i == e.correctIndex) const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 21),
                  if (submitted && i == selected && i != e.correctIndex)
                    Icon(Icons.cancel, color: theme.colorScheme.error, size: 21),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildInput(BuildContext context, ThemeData theme, Exercise e) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          enabled: !submitted,
          autofocus: true,
          enableSuggestions: false,
          autocorrect: false,
          textInputAction: TextInputAction.done,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
          decoration: const InputDecoration(
            hintText: '在此输入日语…',
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 8),
        Text('输入法提示：日语输入候选未确认时，请先按空格/回车确认候选，再提交。',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }

  Widget _buildFeedback(BuildContext context, ThemeData theme, Exercise e) {
    final color = correct ? const Color(0xFF2E7D32) : theme.colorScheme.error;
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(correct ? Icons.check_circle_rounded : Icons.error_outline_rounded, color: color, size: 21),
              const SizedBox(width: 8),
              Text(correct ? '回答正确' : '需要调整', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: color)),
            ],
          ),
          const SizedBox(height: 8),
          if (!correct)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text('参考答案：${e.answer}', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
          Text(e.explanation, style: theme.textTheme.bodySmall?.copyWith(height: 1.6)),
        ],
      ),
    );
  }

  Widget _buildSummary(BuildContext context, ThemeData theme) {
    final total = results.length;
    final ok = results.where((r) => r['ok'] == true).length;
    final accuracy = total == 0 ? 0 : (ok * 100 / total).round();
    return Scaffold(
      appBar: AppBar(title: const Text('练习完成')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: kTeal.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.celebration_rounded, size: 46, color: kTeal),
                    const SizedBox(height: 10),
                    Text('完成 $total 题 · 正确 $ok 题', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text('正确率 $accuracy%', style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              if (results.any((r) => r['ok'] != true)) ...[
                const SectionHeader('需要再看一眼'),
                ...results.where((r) => r['ok'] != true).map((r) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r['prompt'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            Text('参考答案：${r['answer']}', style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                    )),
              ],
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.check_rounded),
                label: const Text('完成并返回'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
