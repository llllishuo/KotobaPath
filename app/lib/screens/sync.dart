// WebDAV 云备份页面：手动上传/下载完整备份，不作自动冲突合并
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../common.dart';
import '../webdav_sync.dart';

class SyncPage extends StatefulWidget {
  final AppState state;
  const SyncPage({super.key, required this.state});

  @override
  State<SyncPage> createState() => _SyncPageState();
}

class _SyncPageState extends State<SyncPage> {
  final TextEditingController url = TextEditingController();
  final TextEditingController user = TextEditingController();
  final TextEditingController password = TextEditingController();
  final WebDavSyncService service = WebDavSyncService();
  bool busy = false;
  String? notice;
  bool isError = false;

  @override
  void initState() {
    super.initState();
    url.text = widget.state.settings.webDavUrl;
    user.text = widget.state.settings.webDavUser;
  }

  @override
  void dispose() {
    url.dispose();
    user.dispose();
    password.dispose();
    service.close();
    super.dispose();
  }

  void _setNotice(String text, {bool error = false}) {
    if (!mounted) return;
    setState(() {
      notice = text;
      isError = error;
    });
  }

  String _friendlyError(Object e) {
    if (e is WebDavException) return e.message;
    return '连接失败或超时。请检查远端文件 URL、网络与服务器是否支持 WebDAV。';
  }

  Future<void> _probe() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final msg = await service.probe(url: url.text, username: user.text.trim(), password: password.text);
      _setNotice(msg);
    } catch (e) {
      _setNotice(_friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<bool> _confirm(String title, String body) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('继续')),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _upload() async {
    if (busy) return;
    final ok = await _confirm(
      '上传备份到远端？',
      '将用本机当前学习进度与设置覆盖远端文件。此操作不会合并远端已有内容。\n\n远端文件：${url.text.trim()}',
    );
    if (!ok) return;
    setState(() => busy = true);
    try {
      final text = widget.state.exportBackup();
      await service.upload(url: url.text, username: user.text.trim(), password: password.text, jsonText: text);
      _setNotice('上传成功：远端备份已更新（${(text.length / 1024).toStringAsFixed(1)} KB）。');
    } catch (e) {
      _setNotice(_friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _download() async {
    if (busy) return;
    final ok = await _confirm(
      '从远端恢复备份？',
      '将用远端备份覆盖本机的学习进度、设置与审校记录。此操作不可撤销。',
    );
    if (!ok) return;
    setState(() => busy = true);
    try {
      final text = await service.download(url: url.text, username: user.text.trim(), password: password.text);
      final error = widget.state.importBackup(text);
      if (error != null) {
        _setNotice(error, error: true);
      } else {
        url.text = widget.state.settings.webDavUrl;
        user.text = widget.state.settings.webDavUser;
        _setNotice('恢复成功：已导入远端备份。');
      }
    } catch (e) {
      _setNotice(_friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('WebDAV 云备份（实验）')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
            children: [
              const NoticeBanner(
                '这是手动远端备份/恢复，不是自动双向同步，不做冲突合并。上传会覆盖远端文件；下载恢复会覆盖本机数据。密码只在当前页面使用，不保存、不进入备份。',
                warn: true,
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('连接信息', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('请填写指向备份文件的完整 WebDAV URL（不是目录）。Nextcloud 示例：https://cloud.example.com/remote.php/dav/files/用户名/KotobaPath/backup.json。请先创建好目录。',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.45)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: url,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: '远端文件 URL',
                        hintText: 'https://…/KotobaPath/backup.json',
                        prefixIcon: Icon(Icons.link_rounded),
                      ),
                      onChanged: (v) => widget.state.updateSettings((s) => s.webDavUrl = v.trim()),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: user,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: '用户名（可选）',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      onChanged: (v) => widget.state.updateSettings((s) => s.webDavUser = v.trim()),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: password,
                      obscureText: true,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: const InputDecoration(
                        labelText: '密码 / 应用专用密码（仅本次使用）',
                        prefixIcon: Icon(Icons.lock_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('推荐使用 HTTPS 和应用专用密码。当前版本不保存密码；离开页面后需重新输入。',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: busy ? null : _probe,
                      icon: const Icon(Icons.wifi_tethering_rounded, size: 18),
                      label: const Text('测试连接'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: busy ? null : _upload,
                      icon: const Icon(Icons.cloud_upload_rounded, size: 18),
                      label: const Text('上传备份'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: busy ? null : _download,
                      icon: const Icon(Icons.cloud_download_rounded, size: 18),
                      label: const Text('下载并恢复'),
                    ),
                  ),
                ],
              ),
              if (busy) ...[
                const SizedBox(height: 14),
                const Center(child: CircularProgressIndicator()),
              ],
              if (notice != null) ...[
                const SizedBox(height: 14),
                NoticeBanner(notice!, warn: isError),
              ],
              const SizedBox(height: 14),
              const NoticeBanner(
                '当前限制：只有本机整包备份/恢复，没有账号体系、后台自动同步、定时同步、字段级合并或冲突解决。多设备同时修改时，后上传者会覆盖先上传者。',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
