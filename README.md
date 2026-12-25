# 言路 KotobaPath

面向中文母语者的日语学习应用，支持 **Windows** 与 **Android**。目标不是只背单词，而是知道“对谁、在什么场合、用哪种语体”说日语，并能听、说、读、写地练习。

![Windows 首次启动界面](docs/screenshot.png)

> **内容状态**：当前内容是 AI 编写的种子样稿（`0.3.0-seed` / 对话 `0.4.0-seed`），尚未经过日语教师或母语编辑逐条审核。敬语、方言、医疗、法律、灾害场景不能作为权威翻译或专业建议。审校工作表在 [review/](review/)。

## 功能概览

- **学习计划**：首次设置目标、每日时长、学习日与偏好；每日任务、连续天数、一周节奏、快捷模式。
- **场景库**：38 个一级领域、200 个场景单元、10 个跨领域功能场景。
- **敬语与非敬语语体**：每个场景提供礼貌/敬语路线与普通/随意路线，标注对象、场合和语体说明；五类敬语、7 个常用动词对照、构词规则。
- **多样练习**：场景语体判断、语义、主动回忆输入、听音辨义、假名双向辨认、单词词义/假名输入、综合挑战、到期复习。
- **多轮情景对话**：13 个情景、41 轮对话，含礼貌/敬语与普通/随意路线；错误反馈、隐藏中文无字幕挑战。
- **口语跟读**：听范例/慢速、录音、回听、三档自评；录音仅临时保存、离开页面删除，不上传、不进入备份。自评不是自动发音评分。
- **间隔复习**：按场景语体、假名、单词分别记录；1/3/7/14/30 天间隔；薄弱项列表。
- **数据与备份**：本地 JSON 持久化；JSON 备份导出/剪贴板复制/导入覆盖；深色模式与设置。
- **内容审校工作流**：`review/` 提供场景、词汇、对话审校 CSV 与说明，所有条目保持 `pending`。

## 目录

```text
app/                         Flutter 双端应用（Windows / Android）
  lib/                       业务、界面、练习、对话、跟读、复习
  assets/content/            curriculum.json / dialogues.json
  test/                      内容完整性、判题与界面测试
  README.md                  应用说明与手动构建命令
docs/screenshot.png          启动界面截图
review/                      日语内容审校表与审校说明
tools/                       内容生成、审校导出、发布构建脚本
产品设计与开发计划.md         产品设计、场景体系、语体研究与分阶段计划
实施进度.md                  已交付、验证结果、构建问题与差距
```

## 构建

前置：Flutter 3.50.x / Dart 3.14.x、Visual Studio 2022+（Windows C++ 桌面工作负载）、Android SDK 36 + Platform 35、NDK 28.2、JDK 17、NuGet CLI。具体环境与国内镜像处理见 [app/README.md](app/README.md)。

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\build_release.ps1
```

脚本会运行 `flutter pub get`、`flutter analyze`、`flutter test`，构建 Windows 与 Android Release，生成 `release/KotobaPath-Windows-x64.zip`、`release/KotobaPath-Android.apk` 与 `release/SHA256SUMS.txt`。

> 仓库不提交安装包与构建产物；请按上述脚本构建。正式发布前仍需完成真机测试、母语审校和正式签名。

## 测试

- `flutter analyze`：No issues found
- `flutter test`：6 项通过（内容完整性、答案归一化、输入判题、首次设置与五个主页面、多轮对话推进、跟读页渲染与自评保存）

## 已知差距

- 日语母语/教师对全部内容的实际审校仍未完成；AI 样稿不能当成已审内容。
- 没有语音识别、自动发音评分或声调/音节级反馈；录音回听与自评需在 Windows/Android 真机验证。
- 多轮对话是固定选项反馈，不是自由角色互换、开放交流或 AI 陪练。
- 只有手动 JSON 备份迁移，没有账号、云同步或自动冲突合并。
- Android 使用模板默认 Debug 签名，Windows 未签名；未上架应用商店，未完成隐私政策与多语言界面。

更多说明见 [实施进度.md](实施进度.md)、[产品设计与开发计划.md](产品设计与开发计划.md) 与 [app/README.md](app/README.md)。
