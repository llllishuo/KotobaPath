// 今日学习：任务、进度、快捷模式与一周节奏
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../common.dart';
import '../exercises.dart';
import '../models.dart';
import 'dialogues.dart';
import 'practice_session.dart';
import 'library.dart';
import 'shadowing.dart';

class TodayPage extends StatelessWidget {
  final ContentRepository repo;
  final AppState state;
  final ExerciseFactory factory;
  const TodayPage({super.key, required this.repo, required this.state, required this.factory});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return '早上好';
    if (h < 18) return '下午好';
    return '晚上好';
  }

  String _dateText() {
    final d = DateTime.now();
    const weekdays = ['一', '二', '三', '四', '五', '六', '日'];
    return '${d.month}月${d.day}日 · 星期${weekdays[d.weekday - 1]}';
  }

  void _start(BuildContext context, String title, List<Exercise> ex, {String? taskId}) {
    if (ex.isEmpty) {
      showSnack(context, '没有可开始的练习：可以先去场景库选一个场景。');
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PracticeSessionPage(title: title, exercises: ex, state: state, taskId: taskId),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tasks = state.buildDailyPlan();
    final done = state.todayDoneCount;
    final progress = done / 4.0;
    final due = state.dueCount;
    final weekly = state.lastSevenDays();
    final preview = state.nextNewScenes(3);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${_greeting()}，欢迎回来', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('${_dateText()} · 目标：${state.settings.goal}${state.settings.preference == '均衡' ? '' : ' · 偏好：${state.settings.preference}'}', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                if (state.streak > 0)
                  Pill('连续 ${state.streak} 天', icon: Icons.local_fire_department_rounded, color: kAmber),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF157F75), Color(0xFF2AA89B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [BoxShadow(color: kTeal.withValues(alpha: 0.22), blurRadius: 20, offset: const Offset(0, 8))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(state.isRestDay ? '今天是休息日' : '今天的日语小步走',
                                style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text(
                              done >= 4 ? '今日任务全部完成 🎉' : '完成 4 件小事，${state.settings.dailyMinutes} 分钟刚刚好',
                              style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800, height: 1.35),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 60,
                        height: 60,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 6,
                              backgroundColor: Colors.white24,
                              color: Colors.white,
                              strokeCap: StrokeCap.round,
                            ),
                            Center(child: Text('$done/4', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15))),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(value: progress, minHeight: 7, backgroundColor: Colors.white24, color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _heroChip(Icons.schedule_rounded, '今日约 ${state.settings.dailyMinutes} 分钟'),
                      _heroChip(Icons.replay_rounded, '待复习 $due 项'),
                      _heroChip(Icons.menu_book_rounded, '已学场景 ${state.studiedSceneCount}/${repo.scenes.length}'),
                    ],
                  ),
                ],
              ),
            ),
            if (state.isRestDay) ...[
              const SizedBox(height: 12),
              const NoticeBanner('今天不在计划学习日内。休息也是计划的一部分；想练时可以随时使用下方快捷模式。'),
            ],
            const SizedBox(height: 14),
            _buildWeek(theme, weekly),
            SectionHeader('今日学习计划', trailing: '今日 ${state.settings.dailyMinutes} 分钟'),
            ...tasks.map((t) => _buildTaskCard(context, theme, t)),
            const SectionHeader('快捷模式'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _quickAction(context, Icons.bolt_rounded, '3 分钟快练', () => _start(context, '3 分钟快练', factory.mixedSession(state, 5))),
                _quickAction(context, Icons.swap_horiz_rounded, '只练语体', () => _start(context, '语体判断', factory.registerSession(8))),
                _quickAction(context, Icons.headphones_rounded, '听音挑战', () => _start(context, '听音辨义', factory.listeningSession(6))),
                _quickAction(context, Icons.forum_rounded, '来段对话', () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => DialogueListPage(repo: repo, state: state),
                ))),
                _quickAction(context, Icons.mic_rounded, '跟读练习', () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ShadowingPage(repo: repo, state: state),
                ))),
              ],
            ),
            if (preview.isNotEmpty) ...[
              const SectionHeader('接下来可以学'),
              ...preview.map((s) => _buildScenePreview(context, theme, s)),
            ],
            const SizedBox(height: 18),
            const NoticeBanner(
              '种子内容提示：38 个领域、200 个场景单元目前为 AI 样稿，尚未逐条完成日语母语审校。练习反馈用于学习，不代替正式翻译、医疗、法律或安全建议。',
              warn: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70, size: 14),
          const SizedBox(width: 5),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildWeek(ThemeData theme, List<MapEntry<String, int>> weekly) {
    const labels = ['一', '二', '三', '四', '五', '六', '日'];
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: weekly.map((e) {
          final d = DateTime.parse(e.key);
          final active = e.value > 0;
          final isToday = e.key == AppState.dayKey(DateTime.now());
          return Expanded(
            child: Column(
              children: [
                Text(labels[d.weekday - 1], style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 7),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active ? kTeal : Colors.transparent,
                    border: Border.all(
                      color: isToday ? kTeal : (active ? kTeal : theme.colorScheme.outlineVariant),
                      width: isToday ? 2 : 1,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: active
                      ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                      : (isToday ? const Icon(Icons.circle, size: 7, color: kTeal) : null),
                ),
                const SizedBox(height: 4),
                Text(active ? '${e.value}' : '·', style: theme.textTheme.labelSmall?.copyWith(color: active ? kTeal : theme.colorScheme.outline)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, ThemeData theme, DailyTask t) {
    final done = state.todayTaskDone[t.id] == true;
    IconData icon;
    switch (t.kind) {
      case 'review':
        icon = Icons.replay_rounded;
        break;
      case 'scenes':
        icon = Icons.explore_rounded;
        break;
      case 'kana':
        icon = Icons.translate_rounded;
        break;
      default:
        icon = Icons.style_rounded;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          final ex = factory.sessionForTask(t, state);
          _start(context, t.title, ex, taskId: t.id);
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: done ? kTeal.withValues(alpha: 0.55) : theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: (done ? kTeal : kAmber).withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: done ? kTeal : kAmber, size: 23),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(t.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, decoration: done ? TextDecoration.lineThrough : null)),
                        const SizedBox(width: 8),
                        Pill('${t.count} 题', color: done ? kTeal : theme.colorScheme.onSurfaceVariant),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(t.subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(done ? Icons.check_circle_rounded : Icons.play_circle_fill_rounded, color: done ? kTeal : theme.colorScheme.primary, size: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickAction(BuildContext context, IconData icon, String text, VoidCallback onTap) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(text),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    );
  }

  Widget _buildScenePreview(BuildContext context, ThemeData theme, Scene s) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => SceneDetailPage(scene: s, repo: repo, state: state, factory: factory),
        )),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
          ),
          child: Row(
            children: [
              Pill(s.level, color: levelColor(s.level)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${s.domainName} · ${s.title}', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text('${s.formal.jp}  /  ${s.casual.jp}', maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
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
