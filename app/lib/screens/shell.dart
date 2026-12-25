// 主导航：桌面侧栏 / 手机底部导航
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../common.dart';
import '../exercises.dart';
import '../models.dart';
import 'library.dart';
import 'practice.dart';
import 'profile.dart';
import 'review.dart';
import 'today.dart';

class MainShell extends StatefulWidget {
  final ContentRepository repo;
  final AppState state;
  const MainShell({super.key, required this.repo, required this.state});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  late final ExerciseFactory factory = ExerciseFactory(widget.repo);

  static const titles = ['今日学习', '场景库', '练习', '复习', '我的'];
  static const icons = [
    Icons.today_rounded,
    Icons.grid_view_rounded,
    Icons.fitness_center_rounded,
    Icons.replay_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pages = [
      TodayPage(repo: widget.repo, state: widget.state, factory: factory),
      LibraryPage(repo: widget.repo, state: widget.state, factory: factory),
      PracticePage(repo: widget.repo, state: widget.state, factory: factory),
      ReviewPage(repo: widget.repo, state: widget.state, factory: factory),
      ProfilePage(repo: widget.repo, state: widget.state),
    ];
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final wide = MediaQuery.of(context).size.width >= 900;
        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                const AppLogo(size: 34),
                const SizedBox(width: 10),
                Text(titles[index]),
              ],
            ),
            actions: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Tooltip(
                    message: '关于内容与版本',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => _showAbout(context),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Pill('内容 0.3', icon: Icons.info_outline_rounded),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: wide
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: index,
                      onDestinationSelected: (i) => setState(() => index = i),
                      labelType: NavigationRailLabelType.all,
                      backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.55),
                      indicatorColor: kTeal.withValues(alpha: 0.14),
                      selectedIconTheme: const IconThemeData(color: kTeal),
                      selectedLabelTextStyle: const TextStyle(color: kTeal, fontWeight: FontWeight.w700, fontSize: 12),
                      destinations: List.generate(
                        titles.length,
                        (i) => NavigationRailDestination(
                          icon: Icon(icons[i]),
                          selectedIcon: Icon(icons[i], color: kTeal),
                          label: Text(titles[i].replaceAll('学习', '')),
                        ),
                      ),
                    ),
                    Expanded(child: IndexedStack(index: index, children: pages)),
                  ],
                )
              : IndexedStack(index: index, children: pages),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: index,
                  onDestinationSelected: (i) => setState(() => index = i),
                  destinations: List.generate(
                    titles.length,
                    (i) => NavigationDestination(
                      icon: Icon(icons[i]),
                      selectedIcon: Icon(icons[i], color: kTeal),
                      label: titles[i].replaceAll('学习', ''),
                    ),
                  ),
                ),
        );
      },
    );
  }

  void _showAbout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('言路 KotobaPath'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('38 个领域 · 200 个场景单元 · 13 段多轮情景对话 · 190 个词汇 · 142 个假名条目'),
              SizedBox(height: 10),
              Text('当前版本是种子内容与学习闭环版本：'),
              SizedBox(height: 4),
              Text('• 场景语体切换（敬语/礼貌路线 vs 普通/随意路线）\n• 多轮情景对话、错误反馈与无字幕挑战\n• 口语跟读：录音、回听与自评（非自动评分）\n• 假名、单词、听音、输入与综合练习\n• 间隔复习、每日计划、手动备份\n• Windows 与 Android 双端'),
              SizedBox(height: 10),
              Text('内容状态：AI 样稿，待日语母语审校。敬语、方言、医疗、法律、灾害内容发布前请勿作为权威依据。', style: TextStyle(color: Color(0xFFB26A00), fontSize: 12)),
            ],
          ),
        ),
        actions: [FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('知道了'))],
      ),
    );
  }
}
