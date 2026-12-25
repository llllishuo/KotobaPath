// 我的：统计、学习设置与本地备份
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../common.dart';
import '../models.dart';
import 'review_mode.dart';
import 'sync.dart';

class ProfilePage extends StatelessWidget {
  final ContentRepository repo;
  final AppState state;
  const ProfilePage({super.key, required this.repo, required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accuracy = state.totalAnswered == 0 ? 0 : (state.totalCorrect * 100 / state.totalAnswered).round();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: kTeal.withValues(alpha: 0.14),
                  child: const Text('言', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: kTeal)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('我的学习', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 3),
                      Text('目标：${state.settings.goal} · 每日 ${state.settings.dailyMinutes} 分钟',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: _tile(theme, '${state.streak}', '连续天数', Icons.local_fire_department_rounded, kAmber)),
                const SizedBox(width: 8),
                Expanded(child: _tile(theme, '${state.totalAnswered}', '累计答题', Icons.edit_note_rounded, kTeal)),
                const SizedBox(width: 8),
                Expanded(child: _tile(theme, '$accuracy%', '正确率', Icons.check_circle_outline_rounded, const Color(0xFF2E7D32))),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _tile(theme, '${state.studiedSceneCount}/${repo.scenes.length}', '已练场景', Icons.explore_rounded, const Color(0xFF1565C0))),
                const SizedBox(width: 8),
                Expanded(child: _tile(theme, '${state.masteredItems}', '较稳项目', Icons.workspace_premium_rounded, const Color(0xFF6A1B9A))),
                const SizedBox(width: 8),
                Expanded(child: _tile(theme, '${state.totalStudied}', '已练项目', Icons.layers_rounded, const Color(0xFF00796B))),
              ],
            ),
            const SectionHeader('学习计划设置'),
            _card(theme, [
              _label(theme, '学习目标'),
              DropdownButtonFormField<String>(
                key: ValueKey('goal-${state.settings.goal}'),
                initialValue: state.settings.goal,
                isExpanded: true,
                items: ['日常生活', '旅行日语', '职场商务', '动漫游戏', '系统学习']
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) state.updateSettings((s) => s.goal = v);
                },
              ),
              const SizedBox(height: 12),
              _label(theme, '每日时长'),
              DropdownButtonFormField<int>(
                key: ValueKey('minutes-${state.settings.dailyMinutes}'),
                initialValue: state.settings.dailyMinutes,
                items: [5, 10, 15, 30, 60]
                    .map((m) => DropdownMenuItem(value: m, child: Text('$m 分钟')))
                    .toList(),
                onChanged: (v) {
                  if (v != null) state.updateSettings((s) => s.dailyMinutes = v);
                },
              ),
              const SizedBox(height: 12),
              _label(theme, '学习偏好'),
              DropdownButtonFormField<String>(
                key: ValueKey('pref-${state.settings.preference}'),
                initialValue: state.settings.preference,
                items: ['均衡', '听力优先', '键盘输入']
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) state.updateSettings((s) => s.preference = v);
                },
              ),
              const SizedBox(height: 12),
              _label(theme, '每周学习日'),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: List.generate(7, (i) {
                  final day = i + 1;
                  final label = ['一', '二', '三', '四', '五', '六', '日'][i];
                  final selected = state.settings.weekdays.contains(day);
                  return FilterChip(
                    label: Text('周$label'),
                    selected: selected,
                    onSelected: (v) {
                      state.updateSettings((s) {
                        final next = s.weekdays.toSet();
                        if (v) {
                          next.add(day);
                        } else if (next.length > 1) {
                          next.remove(day);
                        }
                        s.weekdays = next.toList()..sort();
                      });
                    },
                  );
                }),
              ),
            ]),
            const SectionHeader('显示与语音'),
            _card(theme, [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('深色模式'),
                subtitle: const Text('跟随按钮手动切换'),
                value: state.settings.darkMode,
                onChanged: (v) => state.updateSettings((s) => s.darkMode = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('显示罗马字'),
                subtitle: const Text('假名表与学习提示中显示'),
                value: state.settings.showRomaji,
                onChanged: (v) => state.updateSettings((s) => s.showRomaji = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('启用系统日语语音'),
                subtitle: const Text('听音题自动播放；设备无日语语音包时自动降级'),
                value: state.settings.ttsEnabled,
                onChanged: (v) => state.updateSettings((s) => s.ttsEnabled = v),
              ),
            ]),
            const SectionHeader('数据与备份'),
            _card(theme, [
              Text('本机保存 · 手动迁移', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              Text('学习进度与设置只保存在本机。可用 JSON 复制到另一台设备粘贴导入；这是手动迁移，不是自动同步。',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.45)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showExport(context),
                      icon: const Icon(Icons.upload_file_rounded, size: 18),
                      label: const Text('导出备份'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showImport(context),
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text('导入备份'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => SyncPage(state: state),
                )),
                icon: const Icon(Icons.cloud_outlined, size: 18),
                label: const Text('WebDAV 云备份（实验）'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
              ),
              if (!state.storageAvailable) ...[
                const SizedBox(height: 8),
                const NoticeBanner('本机存储路径不可用，本次学习进度可能只保存在内存中；请先导出备份。', warn: true),
              ],
            ]),
            const SectionHeader('内容与审核'),
            _card(theme, [
              Row(
                children: [
                  const Icon(Icons.library_books_outlined, size: 19, color: kTeal),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('${repo.domains.length} 个领域 · ${repo.scenes.length} 个场景单元 · ${repo.dialogues.length} 段情景对话 · ${repo.words.length} 词汇 · ${repo.kana.length} 假名',
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, height: 1.45)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('内容版本：${repo.contentVersion} · 审核状态：AI 样稿 / 待母语审校',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 6),
              Text('已完成多轮对话：${state.completedDialogueCount}/${repo.dialogues.length} · 已自评跟读：${state.shadowingCount} 项 · 多轮对话、场景与词汇均为 AI 样稿，正式发布前需要日语教师或母语编辑逐条审校。',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.45)),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ReviewModePage(repo: repo, state: state),
                )),
                icon: const Icon(Icons.fact_check_outlined, size: 18),
                label: Text('本地审校模式（待审 ${state.reviewCount('pending')} 项）'),
              ),
            ]),
            const SizedBox(height: 14),
            const NoticeBanner('隐私提示：学习进度与设置默认只保存在本机；使用 WebDAV 时会把你主动选择的备份发送到你自己配置的服务器；口语识别会调用设备的系统语音服务。应用没有账号体系、统计埋点或开发者云端账户。详见项目 PRIVACY.md。'),
          ],
        ),
      ),
    );
  }

  Widget _tile(ThemeData theme, String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 1),
          Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _card(ThemeData theme, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _label(ThemeData theme, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
    );
  }

  Future<void> _showExport(BuildContext context) async {
    final text = state.exportBackup();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('导出学习备份'),
          content: SizedBox(
            width: 620,
            height: 340,
            child: SingleChildScrollView(
              child: SelectableText(text, style: const TextStyle(fontFamily: 'monospace', fontSize: 11, height: 1.4)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: text));
                if (dialogContext.mounted) showSnack(dialogContext, '已复制备份 JSON，请在另一台设备导入。');
              },
              child: const Text('复制全部'),
            ),
            FilledButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('关闭')),
          ],
        );
      },
    );
  }

  Future<void> _showImport(BuildContext context) async {
    final controller = TextEditingController();
    String? error;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (sheetContext, setState) {
            return AlertDialog(
              title: const Text('导入学习备份'),
              content: SizedBox(
                width: 620,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('粘贴从「导出备份」复制来的完整 JSON。导入会覆盖当前本机进度与设置。'),
                    const SizedBox(height: 10),
                    TextField(
                      controller: controller,
                      maxLines: 8,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                      decoration: const InputDecoration(hintText: '{ "schema": 1, ... }'),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: () async {
                            final data = await Clipboard.getData(Clipboard.kTextPlain);
                            if (data?.text != null) {
                              controller.text = data!.text!;
                              setState(() {});
                            }
                          },
                          icon: const Icon(Icons.content_paste_rounded, size: 17),
                          label: const Text('从剪贴板粘贴'),
                        ),
                      ],
                    ),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12)),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('取消')),
                FilledButton(
                  onPressed: () {
                    final err = state.importBackup(controller.text);
                    if (err != null) {
                      setState(() => error = err);
                    } else {
                      Navigator.of(dialogContext).pop();
                      showSnack(context, '备份已导入。');
                    }
                  },
                  child: const Text('导入并覆盖'),
                ),
              ],
            );
          },
        );
      },
    );
    controller.dispose();
  }
}
