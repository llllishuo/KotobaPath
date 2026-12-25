<div align="center">

![言路 KotobaPath](docs/banner.png)

**面向中文母语者的日语学习应用 · Windows / Android**

不是只把句子背对，而是知道**对谁、在什么场合、用哪种语体**说日语。

[![Flutter](https://img.shields.io/badge/Flutter-3.50.4-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Android-0F766E)](#下载)
[![Tests](https://img.shields.io/badge/tests-8%20passing-0F766E)](#质量与验证)
[![Release](https://img.shields.io/badge/release-v1.0.0--test-F59E0B)](https://github.com/llllishuo/KotobaPath/releases/tag/v1.0.0-test)
[![Content](https://img.shields.io/badge/content-AI%20seed%20%C2%B7%20pending%20review-F59E0B)](#内容状态)

[下载](#下载) · [功能](#功能地图) · [内容体系](#内容体系) · [构建](#构建) · [审校](#内容审校) · [路线图](#路线图)

</div>

---

> [!WARNING]
> **这是内测预发布版。** 应用可以运行，核心学习闭环完整，但全部日语内容为 AI 种子样稿，尚未经过日语教师或母语编辑逐条审核。敬语、方言、医疗、法律、灾害等场景不能作为权威翻译或专业建议。  
> Windows 包未签名，Android 包使用项目本地发布密钥签名（内测签名密钥，未提交仓库）；正式发布前仍需真机测试、应用商店签名与母语审校。

## 下载

**当前发行：** [v1.0.0-test · 双端内测包](https://github.com/llllishuo/KotobaPath/releases/tag/v1.0.0-test)（GitHub Pre-release）

| 平台 | 安装包 | 大小 | 说明 |
|---|---|---:|---|
| Windows x64 | [KotobaPath-Windows-x64.zip](https://github.com/llllishuo/KotobaPath/releases/download/v1.0.0-test/KotobaPath-Windows-x64.zip) | 约 12 MB | 解压后运行 `kotobapath.exe`；未签名，SmartScreen 可能提示 |
| Android | [KotobaPath-Android.apk](https://github.com/llllishuo/KotobaPath/releases/download/v1.0.0-test/KotobaPath-Android.apk) | 约 51 MB | Android 7.0+（minSdk 24）；项目本地发布密钥签名；需允许安装未知来源应用 |
| 校验 | [SHA256SUMS.txt](https://github.com/llllishuo/KotobaPath/releases/download/v1.0.0-test/SHA256SUMS.txt) | — | 下载后核对文件完整性 |

> 安装包由 `tools/build_release.ps1` 生成；仓库不提交二进制，发行附件与源码提交一一对应。

## 为什么是言路

- **场景先行**：从点餐、问路、就医、租房、职场请求到面试、邻里沟通，学的是能直接使用的整句与回应。
- **语体并行**：同一场景同时给出**礼貌 / 敬语路线**与**普通 / 随意路线**，并说明对象、场合与语体。
- **学完就练**：语体判断、语义理解、主动回忆、听音、假名、词汇、多轮对话和跟读回听构成闭环。
- **留下记录**：每日计划、间隔复习、连续天数、薄弱项、对话完成与跟读自评都可回看。
- **可被审校**：内容不是“写完就算”，应用内提供审校模式，CSV / JSON 都能导出、校验和回传。

## 功能地图

| 模块 | 你能做什么 |
|---|---|
| **今日学习** | 根据目标、每日时长、学习日与偏好生成 4 项任务；查看进度、连续天数与一周节奏；听力优先/键盘输入会改变新场景与综合挑战的题型配比 |
| **场景库** | 浏览 38 个领域、200 个场景单元；搜索、收藏、对照礼貌/随意路线、听系统日语朗读 |
| **语体体系** | 五类敬语说明、7 个常用动词对照、3 条构词规则；每个场景标注对象、场合与语体 |
| **基础练习** | 假名表、假名↔罗马字、假名听辨、词汇词义与假名输入 |
| **综合练习** | 场景语体判断、语义选择、主动回忆输入、听音辨义、综合挑战 |
| **整句听写** | 只给音频与场合线索，写出完整句子；可重复播放，纳入场景语体复习与综合挑战 |
| **多轮对话** | 13 个情景、41 轮对话；逐轮选择回应或自由输入（参考句字面比对），错误反馈后重试，可隐藏中文做无字幕挑战 |
| **口语跟读** | 听范例 / 慢速、录音、回听、三档自评；实验性语音识别检查（字面相似度，非音素评分）；录音仅临时保存，离页删除，不上传 |
| **间隔复习** | 按场景语体、假名、单词分别记录；1/3/7/14/30 天间隔；答错约 10 分钟重现；薄弱项 |
| **内容审校** | 应用内按场景/对话/词汇逐条标记待审/通过/需修改、填写意见、导出 JSON；外部 CSV/JSON 校验；共 403 项覆盖 |
| **数据与备份** | 本地 JSON 持久化；备份导出、剪贴板复制、导入覆盖；深色模式与设置 |
| **WebDAV 云备份（实验）** | 兼容 Nextcloud/群晖等标准 WebDAV；手动上传/下载恢复、测试连接、Basic Auth；**合并并同步（ETag/If-Match 并发保护）**，设置以本机为准；密码不持久化，不是无损 CRDT |

## 界面预览

| 今日学习 | 首次设置 |
|---|---|
| ![Windows 今日学习页面](docs/screenshot_today.png) | ![Windows 首次设置页面](docs/screenshot.png) |

> 截图为 Windows 实机窗口。首次设置页展示目标选择；今日学习页展示每日任务、连续学习与已学场景。

## 内容体系

| 维度 | 当前规模 |
|---|---:|
| 一级领域 | 38 |
| 场景单元（另含 10 个综合功能场景） | 200 |
| 多轮情景对话 | 13 段 / 41 轮 |
| 词汇 | 190 |
| 假名条目 | 142（46+46 基本，25+25 浊音/半浊音） |
| 敬语说明 | 5 类 + 7 个动词对照 + 3 条构词规则 |

每个场景提供两种语体路线：

| 路线 | 适用 | 例 |
|---|---|---|
| **礼貌 / 敬语** | 初次见面、服务、职场、长辈、正式场合 | 「かしこまりました」「ご確認いただけますか」 |
| **普通 / 随意** | 朋友、家人、同辈私下交流 | 「わかった」「見てくれる？」 |

场景覆盖日常生活、旅行、职场商务、动漫游戏、社会与公共服务、语言学习、故障与应急、SNS 与网络、情感与关系、身心与无障碍、消费与契约、媒体与文艺、跨文化、规则与权利、技术与其他专业领域；另设「综合功能」用于跨场景功能表达。

## 学习闭环

```mermaid
flowchart LR
    A[设定目标与时间] --> B[今日 4 项任务]
    B --> C[场景 / 假名 / 词汇 / 对话 / 跟读]
    C --> D[练习与即时反馈]
    D --> E[间隔复习与薄弱项]
    E --> B
    C --> F[记录进度 / 自评 / 对话完成]
    F --> G[本地备份与恢复]
    G --> H[内容审校与改进]
```

## 快速开始

### 使用发行包

1. **Windows**：下载 `KotobaPath-Windows-x64.zip`，解压到任意目录，运行 `kotobapath.exe`。
2. **Android**：下载 `KotobaPath-Android.apk`，在手机上允许安装未知来源应用后安装。
3. 首次启动选择学习目标、每日时长、学习日与偏好，即可开始今日学习。

### 从源码构建

前置：Flutter 3.50.x / Dart 3.14.x、Visual Studio 2022+（Windows C++ 桌面工作负载）、Android SDK 36 + Platform 35、NDK 28.2、JDK 17、NuGet CLI。完整环境与镜像说明见 [app/README.md](app/README.md)。

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\build_release.ps1
```

脚本依次执行 `flutter pub get`、`flutter analyze`、`flutter test`，构建 Windows 与 Android Release，并生成：

```text
release/KotobaPath-Windows-x64.zip
release/KotobaPath-Android.apk
release/SHA256SUMS.txt
```

手动构建：

```powershell
cd app
flutter pub get
flutter analyze
flutter test
flutter build windows --release
flutter build apk --release
```

## 内容审校

当前 `review/review_status.json` 初始快照显示：**场景 200 条待审、对话 13 条待审、词汇 190 条待审**（共 403 项）。审校不是走过场，而是发布前的硬门槛。

**方式一：应用内审校**

`我的学习 → 内容与审核 → 本地审校模式`：逐条选择“待审 / 通过 / 需修改”，填写审校人与意见，导出 JSON。

**方式二：工作表审校**

审校表位于 [review/](review/)：场景 400 行路线、词汇 190 行、对话 41 轮，附 [审校说明](review/审校说明.md)。

**回传与校验**

```powershell
python tools/apply_review.py review/review_result.json
```

脚本校验条目 ID 与状态，生成 `review/review_status.json` 与 [审校结果摘要](review/审校结果摘要.md)，未填写条目自动保持 `pending`。它不会自动修改课程内容，更不会把未审内容标为通过。

重点检查项：敬语方向、关系与场合、自然度与翻译、可接受答案是否唯一、错误反馈是否正确，以及医疗、用药、法律、灾害、诈骗、消费合同等高风险内容。

## 质量与验证

| 检查 | 结果 |
|---|---|
| `flutter analyze` | No issues found |
| `flutter test` | 17 项通过：内容完整性、答案归一化、输入判题、整句听写、学习偏好题型组合、语音识别字面相似度、Android 网络/录音/语音查询 Manifest、首次设置与五个主页面、多轮对话选择/自由回答、跟读自评、审校默认待审/导出、场景与词汇审校保存、WebDAV 上传/下载/ETag/If-Match、备份合并规则与页面渲染 |
| Windows Release | 构建成功，zip 解压后窗口可启动并响应 |
| Android Release | 构建成功，`aapt` 核对包名、SDK、权限、资源与三 ABI 引擎库 |
| 审校导出校验 | 全待审 JSON 验证通过：场景 200 / 对话 13 / 词汇 190 均保持 pending |

> 仍需在真实设备上人工验证：Android 触摸、输入法、麦克风录放、TTS、后台恢复，以及 Windows 麦克风录放。

## 项目结构

```text
app/                         Flutter 双端应用（Windows / Android）
  lib/
    models.dart              内容模型与仓库加载
    app_state.dart           设置、计划、SRS、备份、审校记录
    exercises.dart           练习工厂与判题
    screens/                 今日、场景、练习、对话、跟读、复习、我的、审校
  assets/content/            curriculum.json / dialogues.json
  test/                      内容完整性、判题与界面测试
docs/                        README 视觉素材与界面截图
review/                      CSV 审校表、审校说明、状态与摘要
tools/                       内容生成、审校校验、发布构建脚本
产品设计与开发计划.md         产品设计、研究与分阶段计划
实施进度.md                  已交付、验证结果与剩余差距
```

## 路线图

- [x] 双端可运行核心学习闭环
- [x] 38 领域 / 200 场景 / 敬语与非敬语路线
- [x] 多轮情景对话、整句听写、口语跟读录音回听
- [x] 间隔复习、每日计划、备份恢复
- [x] 应用内审校与 CSV/JSON 审校工作流
- [x] Windows / Android Release 构建与 GitHub 预发布
- [ ] 日语母语/教师逐条审校全部内容并完成人工录音
- [ ] 声学/音素级发音评分、声调与音节级反馈（当前只有实验性识别字面相似度）
- [x] 口语跟读、录音回听与实验性语音识别检查
- [x] 对话自由输入（参考句字面比对）
- [ ] 自动语义评估、自由角色互换、开放对话与 AI 陪练
- [x] WebDAV 手动备份/恢复与合并同步（ETag 并发保护，非自动同步）
- [ ] 账号、后台自动云同步、冲突询问界面与无损合并
- [ ] Android 真机矩阵、应用商店上传/签名与上架、Windows 代码签名、隐私政策托管与多语言界面

## 文档

- [设计与开发计划](产品设计与开发计划.md)
- [实施进度与已知差距](实施进度.md)
- [应用说明与手动构建](app/README.md)
- [隐私说明](PRIVACY.md)
- [发布前检查清单](docs/RELEASE_CHECKLIST.md)
- [内容审校说明](review/审校说明.md)
- [审校状态快照](review/review_status.json)
- [Pre-release v1.0.0-test 发行说明](docs/release-v1.0.0-test.md)

## 许可与使用

仓库当前未声明开源许可证。代码与内容默认保留所有权利；如需复用、再分发或商用，请先与仓库所有者联系。应用中的日语内容为 AI 样本，正式使用前请以母语审校版本为准。
