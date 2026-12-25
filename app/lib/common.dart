// 通用 UI 小组件、颜色与内容键描述
import 'package:material_ui/material_ui.dart';

import 'models.dart';

const kTeal = Color(0xFF168C80);
const kAmber = Color(0xFFE9A23B);
const kInk = Color(0xFF202D31);
const kPaper = Color(0xFFF8F9F6);

IconData iconForDomain(String name) {
  switch (name) {
    case 'restaurant':
      return Icons.restaurant;
    case 'shopping_bag':
      return Icons.shopping_bag;
    case 'directions_bus':
      return Icons.directions_bus;
    case 'hotel':
      return Icons.hotel;
    case 'medical_services':
      return Icons.medical_services;
    case 'home':
      return Icons.home;
    case 'account_balance':
      return Icons.account_balance;
    case 'savings':
      return Icons.savings;
    case 'local_shipping':
      return Icons.local_shipping;
    case 'smartphone':
      return Icons.smartphone;
    case 'family_restroom':
      return Icons.family_restroom;
    case 'groups':
      return Icons.groups;
    case 'favorite':
      return Icons.favorite;
    case 'diversity_3':
      return Icons.diversity_3;
    case 'handshake':
      return Icons.handshake;
    case 'volunteer_activism':
      return Icons.volunteer_activism;
    case 'person_add':
      return Icons.person_add;
    case 'forum':
      return Icons.forum;
    case 'public':
      return Icons.public;
    case 'school':
      return Icons.school;
    case 'work':
      return Icons.work;
    case 'badge':
      return Icons.badge;
    case 'business_center':
      return Icons.business_center;
    case 'science':
      return Icons.science;
    case 'videocam':
      return Icons.videocam;
    case 'diversity_1':
      return Icons.diversity_1;
    case 'luggage':
      return Icons.luggage;
    case 'self_improvement':
      return Icons.self_improvement;
    case 'celebration':
      return Icons.celebration;
    case 'sports_esports':
      return Icons.sports_esports;
    case 'chat':
      return Icons.chat;
    case 'mail':
      return Icons.mail;
    case 'alternate_email':
      return Icons.alternate_email;
    case 'videogame_asset':
      return Icons.videogame_asset;
    case 'campaign':
      return Icons.campaign;
    case 'map':
      return Icons.map;
    case 'warning':
      return Icons.warning_amber_rounded;
    case 'gavel':
      return Icons.gavel;
    default:
      return Icons.auto_awesome;
  }
}

Color levelColor(String level) {
  switch (level) {
    case 'A0':
      return const Color(0xFF2E7D32);
    case 'A1':
      return const Color(0xFF1565C0);
    case 'A2':
      return const Color(0xFFE65100);
    case 'B1':
      return const Color(0xFF6A1B9A);
    default:
      return kTeal;
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color? color;
  final Color? background;
  final IconData? icon;
  const Pill(this.text, {super.key, this.color, this.background, this.icon});

  @override
  Widget build(BuildContext context) {
    final c = color ?? kTeal;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background ?? c.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: c),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              color: c,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? trailing;
  final VoidCallback? onTap;
  const SectionHeader(this.title, {super.key, this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 0.2),
            ),
          ),
          if (trailing != null)
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Text(
                  trailing!,
                  style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 13),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class NoticeBanner extends StatelessWidget {
  final String text;
  final bool warn;
  const NoticeBanner(this.text, {super.key, this.warn = false});

  @override
  Widget build(BuildContext context) {
    final color = warn ? kAmber : kTeal;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(warn ? Icons.info_outline : Icons.verified_outlined, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 44});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF168C80), Color(0xFF31B7A7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: kTeal.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        '言',
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.48,
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
      ),
    );
  }
}

void showSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));
}

String describeKey(ContentRepository repo, String key) {
  if (key.startsWith('scene:')) {
    final parts = key.split(':');
    if (parts.length >= 4) {
      final s = repo.sceneById(parts.sublist(0, 3).join(':'));
      if (s != null) {
        final formal = parts.last == 'p';
        final v = formal ? s.formal : s.casual;
        return '${s.domainName} · ${s.title} · ${v.label}：${v.jp}';
      }
    }
  }
  if (key.startsWith('kana:')) {
    final k = repo.kanaById(key);
    if (k != null) return '${k.scriptName} · ${k.kana}（${k.romaji}）';
  }
  if (key.startsWith('word:')) {
    final w = repo.wordById(key);
    if (w != null) return '单词 · ${w.kanji}（${w.kana}）${w.cn}';
  }
  return key;
}
