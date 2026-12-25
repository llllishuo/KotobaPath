// 远端/本机备份的确定性合并规则。不是无损 CRDT，也不合并设备设置。
Map<String, dynamic> mergeBackupMaps(Map<String, dynamic> local, Map<String, dynamic> remote) {
  Map<String, dynamic> asMap(dynamic v) => v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
  List<String> asStrings(dynamic v) => v is List ? v.map((e) => e.toString()).toList() : <String>[];

  // 学习条目：保留最近一次学习的那份记录；时间相同则取更高等级/正确数。
  final lp = asMap(local['progress']);
  final rp = asMap(remote['progress']);
  final progress = <String, dynamic>{};
  for (final key in {...lp.keys, ...rp.keys}) {
    final a = asMap(lp[key]);
    final b = asMap(rp[key]);
    Map<String, dynamic> chosen;
    if (a.isEmpty) {
      chosen = b;
    } else if (b.isEmpty) {
      chosen = a;
    } else {
      final da = DateTime.tryParse(a['last']?.toString() ?? '');
      final db = DateTime.tryParse(b['last']?.toString() ?? '');
      if (db != null && (da == null || db.isAfter(da))) {
        chosen = b;
      } else if (da != null && (db == null || da.isAfter(db))) {
        chosen = a;
      } else {
        final boxA = a['box'] as int? ?? 0;
        final boxB = b['box'] as int? ?? 0;
        final correctA = a['correct'] as int? ?? 0;
        final correctB = b['correct'] as int? ?? 0;
        chosen = (boxB > boxA || (boxB == boxA && correctB > correctA)) ? b : a;
      }
    }
    progress[key] = chosen;
  }

  // 收藏/完成对话取并集；自评取较高档。
  final favorites = <String>{...asStrings(local['favorites']), ...asStrings(remote['favorites'])};
  final dialogues = <String>{...asStrings(local['completedDialogues']), ...asStrings(remote['completedDialogues'])};
  final lr = asMap(local['shadowingRatings']);
  final rr = asMap(remote['shadowingRatings']);
  final ratings = <String, int>{};
  for (final key in {...lr.keys, ...rr.keys}) {
    final a = lr[key] as int? ?? 0;
    final b = rr[key] as int? ?? 0;
    ratings[key] = b > a ? b : a;
  }

  // 审校：按 reviewUpdated 选较新者。
  final ls = asMap(local['reviewStatuses']);
  final rs = asMap(remote['reviewStatuses']);
  final lc = asMap(local['reviewComments']);
  final rc = asMap(remote['reviewComments']);
  final lu = asMap(local['reviewUpdated']);
  final ru = asMap(remote['reviewUpdated']);
  final statuses = <String, dynamic>{};
  final comments = <String, dynamic>{};
  final updated = <String, dynamic>{};
  for (final key in {...ls.keys, ...rs.keys}) {
    final aTime = DateTime.tryParse(lu[key]?.toString() ?? '');
    final bTime = DateTime.tryParse(ru[key]?.toString() ?? '');
    final useRemote = rs.containsKey(key) &&
        (!ls.containsKey(key) || (bTime != null && (aTime == null || bTime.isAfter(aTime))));
    statuses[key] = useRemote ? rs[key] : ls[key];
    comments[key] = useRemote ? (rc[key] ?? '') : (lc[key] ?? '');
    updated[key] = useRemote ? (ru[key] ?? '') : (lu[key] ?? '');
  }

  // 每日学习量取较大值（避免同一批数据重复相加）；累计计数取较大值。
  final ll = asMap(local['studyLog']);
  final rl = asMap(remote['studyLog']);
  final study = <String, int>{};
  for (final key in {...ll.keys, ...rl.keys}) {
    final a = ll[key] as int? ?? 0;
    final b = rl[key] as int? ?? 0;
    study[key] = b > a ? b : a;
  }
  int maxInt(String key) {
    final a = local[key] as int? ?? 0;
    final b = remote[key] as int? ?? 0;
    return b > a ? b : a;
  }

  return {
    'schema': 1,
    'exportedAt': DateTime.now().toIso8601String(),
    // 设备设置（目标、时长、外观、服务 URL 等）以本机为准。
    'settings': local['settings'] ?? remote['settings'] ?? {},
    'progress': progress,
    'favorites': favorites.toList()..sort(),
    'completedDialogues': dialogues.toList()..sort(),
    'shadowingRatings': ratings,
    'reviewStatuses': statuses,
    'reviewComments': comments,
    'reviewUpdated': updated,
    'studyLog': study,
    'totalAnswered': maxInt('totalAnswered'),
    'totalCorrect': maxInt('totalCorrect'),
  };
}
