// 复习中心：到期、掌握度与薄弱项
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../common.dart';
import '../exercises.dart';
import '../models.dart';
import 'practice_session.dart';

class ReviewPage extends StatelessWidget {
  final ContentRepository repo;
  final AppState state;
  final ExerciseFactory factory;
  const ReviewPage({super.key, required this.repo, required this.state, required this.factory});

  String _dueText(DateTime? d) {
    if (d == null) return '现在';
    final now = DateTime.now();
    final sameDay = d.year == now.year && d.month == now.month && d.day == now.day;
    final hm = '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    if (sameDay) return '今天 $hm';
    return '${d.month}月${d.day}日 $hm';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final due = state.dueItems;
    final studied = state.totalStudied;
    final mastered = state.masteredItems;
    final accuracy = state.totalAnswered == 0 ? 0 : (state.totalCorrect * 100 / state.totalAnswered).round();
    final dueList = due.take(20).toList();
    final weak = state.weakestItems(8);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
          children: [
            Text('复习', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('按语体、场景与知识点分别复习；不是整章重来。',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(color: kTeal.withValues(alpha: 0.11), borderRadius: BorderRadius.circular(18)),
                    child: const Icon(Icons.replay_rounded, size: 32, color: kTeal),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(due.isEmpty ? '暂无到期复习' : '${due.length} 项到期', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(due.isEmpty ? '可以开始一次薄弱项巩固，或去学新场景。' : '建议先复习，再开始新内容。',
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: () {
                      final ex = factory.reviewSession(state, limit: 10);
                      if (ex.isEmpty) {
                        showSnack(context, '还没有可复习的内容：先完成一个场景练习。');
                        return;
                      }
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => PracticeSessionPage(title: '到期复习', exercises: ex, state: state),
                      ));
                    },
                    child: Text(due.isEmpty ? '巩固薄弱项' : '开始复习'),
                  ),
                ],
              ),
            ),
            const SectionHeader('学习概览'),
            Row(
              children: [
                Expanded(child: _stat(theme, '$studied', '已练项目')),
                const SizedBox(width: 8),
                Expanded(child: _stat(theme, '$mastered', '较稳项目')),
                const SizedBox(width: 8),
                Expanded(child: _stat(theme, '$accuracy%', '总正确率')),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _stat(theme, '${state.studiedSceneCount}/${repo.scenes.length}', '已练场景')),
                const SizedBox(width: 8),
                Expanded(child: _stat(theme, '${state.streak}', '连续天数')),
                const SizedBox(width: 8),
                Expanded(child: _stat(theme, '${state.totalAnswered}', '累计答题')),
              ],
            ),
            if (dueList.isNotEmpty) ...[
              const SectionHeader('到期清单'),
              ...dueList.map((key) => Container(
                    margin: const EdgeInsets.only(bottom: 7),
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.schedule_rounded, size: 17, color: kAmber),
                        const SizedBox(width: 8),
                        Expanded(child: Text(describeKey(repo, key), maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall)),
                        const SizedBox(width: 8),
                        Text(_dueText(state.progress[key]?.due), style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  )),
            ],
            if (weak.isNotEmpty) ...[
              const SectionHeader('薄弱项'),
              ...weak.map((key) {
                final p = state.progress[key];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(
                    children: [
                      Expanded(child: Text(describeKey(repo, key), maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall)),
                      const SizedBox(width: 8),
                      Pill('等级 ${p?.box ?? 0}', color: kAmber),
                    ],
                  ),
                );
              }),
            ],
            const SizedBox(height: 14),
            const NoticeBanner(
              '间隔复习起点：答对后按 1 / 3 / 7 / 14 / 30 天延长；答错后约 10 分钟再出现并降低等级。同一内容的不同语体、听辨与输入分开记录，不把“会词形”当成“会用”。',
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(ThemeData theme, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: kTeal)),
          const SizedBox(height: 2),
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
