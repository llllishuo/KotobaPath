// 可选 WebDAV 云备份：上传/下载完整备份 JSON（手动迁移，不做自动合并）
import 'dart:convert';

import 'package:http/http.dart' as http;

class WebDavException implements Exception {
  final String message;
  WebDavException(this.message);
  @override
  String toString() => message;
}

class WebDavFile {
  final String text;
  final String? etag;
  WebDavFile(this.text, this.etag);
}

class WebDavSyncService {
  final http.Client _client;
  WebDavSyncService({http.Client? client}) : _client = client ?? http.Client();

  static Uri parseUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https') || uri.host.isEmpty) {
      throw WebDavException('请输入完整的 http(s) 远端文件 URL。');
    }
    return uri;
  }

  Map<String, String> _headers(String username, String password, {String? contentType}) {
    final headers = <String, String>{
      'User-Agent': 'KotobaPath/1.0',
      'Accept': 'application/json, text/plain, */*',
    };
    if (username.isNotEmpty || password.isNotEmpty) {
      headers['Authorization'] = 'Basic ${base64Encode(utf8.encode('$username:$password'))}';
    }
    if (contentType != null) headers['Content-Type'] = contentType;
    return headers;
  }

  String _friendly(int code) {
    if (code == 401 || code == 403) return '认证失败：请检查用户名与密码/应用专用密码。';
    if (code == 404) return '远端文件不存在（首次使用请先上传备份）。';
    if (code == 405) return 'WebDAV 服务器不允许此操作（需要支持 PUT 与 GET）。';
    if (code == 507) return '远端存储空间不足。';
    if (code >= 500) return '远端服务暂时异常（HTTP $code）。';
    return '请求失败（HTTP $code）。';
  }

  Future<void> upload({
    required String url,
    required String username,
    required String password,
    required String jsonText,
    String? ifMatch,
  }) async {
    final uri = parseUrl(url);
    final headers = _headers(username, password, contentType: 'application/json; charset=utf-8');
    if (ifMatch != null && ifMatch.isNotEmpty) headers['If-Match'] = ifMatch;
    final resp = await _client
        .put(uri, headers: headers, body: utf8.encode(jsonText))
        .timeout(const Duration(seconds: 45));
    if (resp.statusCode == 412) {
      throw WebDavException('远端文件已被其他设备修改（HTTP 412）。本次未写入，请重新合并同步。');
    }
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw WebDavException(_friendly(resp.statusCode));
    }
  }

  /// 读取远端文件；404 返回 null（表示尚未创建备份）。
  Future<WebDavFile?> fetch({
    required String url,
    required String username,
    required String password,
  }) async {
    final uri = parseUrl(url);
    final resp = await _client
        .get(uri, headers: _headers(username, password))
        .timeout(const Duration(seconds: 45));
    if (resp.statusCode == 404) return null;
    if (resp.statusCode != 200) throw WebDavException(_friendly(resp.statusCode));
    final text = utf8.decode(resp.bodyBytes, allowMalformed: true);
    if (text.trim().isEmpty) throw WebDavException('远端文件为空，无法同步。');
    return WebDavFile(text, resp.headers['etag']);
  }

  Future<String> download({
    required String url,
    required String username,
    required String password,
  }) async {
    final file = await fetch(url: url, username: username, password: password);
    if (file == null) throw WebDavException('远端文件不存在（首次使用请先上传备份）。');
    return file.text;
  }

  Future<String> probe({
    required String url,
    required String username,
    required String password,
  }) async {
    final uri = parseUrl(url);
    final resp = await _client
        .get(uri, headers: _headers(username, password))
        .timeout(const Duration(seconds: 30));
    if (resp.statusCode == 200) return '连接成功：远端已有备份文件。';
    if (resp.statusCode == 404) return '连接成功：远端尚无备份文件，首次请使用“上传备份”。';
    throw WebDavException(_friendly(resp.statusCode));
  }

  void close() => _client.close();
}
