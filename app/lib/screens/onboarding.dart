// 首次使用：学习目标、每日时间、学习日与偏好
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../common.dart';
import '../models.dart';

class OnboardingPage extends StatefulWidget {
  final ContentRepository repo;
  final AppState state;
  const OnboardingPage({super.key, required this.repo, required this.state});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  String goal = '日常生活';
  int minutes = 15;
  List<int> weekdays = [1, 2, 3, 4, 5, 6, 7];
  String preference = '均衡';

  static const goals = {
    '日常生活': '点餐、购物、出行、邻里与闲聊',
    '旅行日语': '交通、住宿、观光、文化体验与求助',
    '职场商务': '汇报、会议、邮件、商务谈判',
    '动漫游戏': '动漫台词、游戏组队、媒体日语与网络语境',
    '系统学习': '从假名到 A2，按领域逐步铺开',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(22, 28, 22, 16),
                    children: [
                      Row(
                        children: [
                          const AppLogo(size: 54),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('言路 KotobaPath', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                                const SizedBox(height: 4),
                                Text('知道今天练什么，也知道换谁、换场合该怎么说。',
                                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      Text('你想先用日语做什么？', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      ...goals.entries.map((e) {
                        final selected = goal == e.key;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => setState(() => goal = e.key),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: selected ? kTeal.withValues(alpha: 0.10) : theme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected ? kTeal : theme.colorScheme.outlineVariant,
                                  width: selected ? 1.6 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off,
                                      color: selected ? kTeal : theme.colorScheme.outline, size: 21),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(e.key, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                                        const SizedBox(height: 2),
                                        Text(e.value, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 14),
                      Text('每天大约学习多久？', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [5, 10, 15, 30, 60].map((m) {
                          return ChoiceChip(
                            label: Text('$m 分钟'),
                            selected: minutes == m,
                            onSelected: (_) => setState(() => minutes = m),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                      Text('每周哪几天学习？', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(7, (i) {
                          final day = i + 1;
                          final label = ['一', '二', '三', '四', '五', '六', '日'][i];
                          final selected = weekdays.contains(day);
                          return FilterChip(
                            label: Text('周$label'),
                            selected: selected,
                            onSelected: (v) {
                              setState(() {
                                if (v) {
                                  weekdays.add(day);
                                } else if (weekdays.length > 1) {
                                  weekdays.remove(day);
                                }
                              });
                            },
                          );
                        }),
                      ),
                      const SizedBox(height: 20),
                      Text('你喜欢怎么练？', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: ['均衡', '听力优先', '键盘输入'].map((p) {
                          return ChoiceChip(
                            label: Text(p),
                            selected: preference == p,
                            onSelected: (_) {
                              setState(() {
                                preference = p;
                                if (p == '听力优先') {
                                  widget.state.settings.ttsEnabled = true;
                                } else if (p == '键盘输入') {
                                  widget.state.settings.ttsEnabled = false;
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 6),
                      Text('听力优先会增加听音与听写；键盘输入会增加拼写与听写。两种偏好都会保留场景语体判断。',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.4)),
                      const SizedBox(height: 18),
                      const NoticeBanner(
                        '当前内置的是 38 个领域、200 个场景单元的种子内容（A 模式：AI 样稿）。敬语、方言、医疗、法律和灾害场景正式发布前仍需日语母语审校；应用会保留待审标记。',
                        warn: true,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: () {
                        final sorted = weekdays.toSet().toList()..sort();
                        widget.state.updateSettings((s) {
                          s.goal = goal;
                          s.dailyMinutes = minutes;
                          s.weekdays = sorted;
                          s.preference = preference;
                        });
                        widget.state.completeOnboarding();
                      },
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('开始学习', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
