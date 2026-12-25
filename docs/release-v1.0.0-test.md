# 言路 KotobaPath · v1.0.0-test 发行说明

**发行类型：** GitHub Pre-release（内测预发布）  
**发行日期：** 2026-12-25（Asia/Shanghai）  
**支持平台：** Windows x64、Android 7.0+（minSdk 24）

## 下载与校验

| 平台 | 文件 | SHA-256 |
|---|---|---|
| Windows x64 | `KotobaPath-Windows-x64.zip` | `ae130e146a5c052d0ceeafee84d4b6805311408a377967df6ece3fca54072365` |
| Android | `KotobaPath-Android.apk` | `547b0acf629ce5db961af62274603053860c983ec1491fcf10dd9b1a26562012` |

校验命令（PowerShell）：

```powershell
Get-FileHash .\KotobaPath-Windows-x64.zip -Algorithm SHA256
Get-FileHash .\KotobaPath-Android.apk -Algorithm SHA256
```

`SHA256SUMS.txt` 同时作为发行附件提供。

## 本版包含

- 38 个领域、200 个场景单元（另含 10 个综合功能场景），每个场景含礼貌/敬语与普通/随意路线。
- 13 段多轮情景对话（41 轮），支持错误反馈、隐藏中文和无字幕挑战；新增自由回答模式（参考句字面比对 85% 通过，不是语义评分）。
- 整句听写：只播放音频与场合线索、要求写出完整句子；支持重复播放，纳入场景语体复习与综合挑战。
- 学习偏好实际参与计划：听力优先 → 听音/听写；键盘输入 → 回忆/听写；均衡 → 混合题型。
- 口语跟读：听范例 / 慢速、录音、回听、三档自评（不是自动发音评分；录音离页删除、不上传）；新增实验性语音识别检查，与参考句做字面相似度比对。
- 假名、词汇、听音、输入、语体判断、语义理解、综合与间隔复习。
- 每日学习计划、连续天数、一周节奏、薄弱项、本地备份/恢复。
- WebDAV 远端备份/恢复（实验）：兼容 Nextcloud/群晖等标准 WebDAV，可测试连接、上传和恢复；新增“合并并同步”：按规则合并后写回，ETag/If-Match 并发保护（远端变化时 HTTP 412 中止）；密码不持久化；学习设置以本机为准；不是无损 CRDT，无后台自动同步。
- 应用内审校模式（场景 200 / 对话 13 / 词汇 190，共 403 项）：逐条“待审 / 通过 / 需修改”、审校意见、导出 JSON；`tools/apply_review.py` 校验并生成摘要。
- Android 主 Manifest 声明 `RECORD_AUDIO` + `INTERNET`，语音识别查询与 TTS 查询；修复了 Release 版此前缺少网络权限、WebDAV/系统语音识别可能无法联网的问题。
- 数据与隐私：见仓库 `PRIVACY.md`（本地数据、临时录音、系统语音识别、WebDAV、权限与删除方式）；正式发布前检查见 `docs/RELEASE_CHECKLIST.md`。
- Windows 与 Android Release 构建脚本，可复现生成安装包与校验值。
- Android 发布签名配置：当前内测 APK 使用项目本地发布密钥（证书 DN：`CN=KotobaPath, OU=Learning, O=KotobaPath, L=Beijing, ST=Beijing, C=CN`），不再是 Android Debug 证书；密钥与密码不提交仓库，需所有者离线备份。

## 安装

### Windows x64

1. 下载并解压 `KotobaPath-Windows-x64.zip`。
2. 运行 `kotobapath.exe`。
3. 若 SmartScreen 提示，选择“更多信息 → 仍要运行”（当前版本未签名，仅用于内测）。

### Android

1. 下载 `KotobaPath-Android.apk`。
2. 在设备上允许安装未知来源应用。
3. 安装并启动；当前 APK 使用项目本地发布密钥签名（`CN=KotobaPath`），仅用于内测；该密钥未提交仓库、未配置应用商店上传密钥，不能直接作为商店发布包。

## 已知限制

- 全部日语内容为 AI 种子样稿，尚未经过日语教师或母语编辑逐条审核；审校状态初始为全部 `pending`。
- 没有声学/音素级发音评分或声调/音节级反馈；只有实验性语音识别字面相似度。识别依赖系统语音服务与日语语言包，Windows 支持为 beta；跟读录音与识别的实际麦克风录放需在 Windows 与 Android 真机人工验证。
- 多轮对话为固定选项反馈，不是自由角色互换、开放交流或 AI 陪练。
- 只有本地备份、WebDAV 手动备份/恢复与带 ETag 的尽力合并同步，没有账号、后台自动云同步、冲突询问界面或无损合并。
- Android 未做真机/模拟器运行测试；Windows 已验证启动与页面渲染，但无交互式麦克风验证。
- Android 已使用项目本地发布密钥内测签名，但密钥未提交、未完成离线备份与 Play 上传密钥配置；Windows 未签名；未上架应用商店；隐私说明已在仓库 `PRIVACY.md`，但尚未托管到公开 URL；无多语言界面。
- 当前内容规模为 200 场景 / 190 词汇 / 142 假名 / 13 对话，未达到设计计划中后期 800–1200 词等目标。

## 验证

- `flutter analyze`：No issues found
- `flutter test`：17 项通过
- `tools/build_release.ps1`：端到端运行成功
- Windows zip：解压后启动，窗口响应正常
- `tools/apply_review.py`：全待审导出校验通过（场景 200、对话 13、词汇 190）
- Android APK：`aapt` 核对包名 `com.kotobapath.kotobapath`、应用名「言路 KotobaPath」、minSdk 24 / targetSdk 36、`RECORD_AUDIO` + `INTERNET` 权限、Flutter 资源与三 ABI 引擎库；`apksigner verify` 确认签名证书 DN 为 `CN=KotobaPath`

## 反馈

请通过 GitHub Issues 反馈问题，并附上平台、复现步骤与预期结果。内容纠错请尽量指出场景/对话 ID、原句、建议说法与依据。
