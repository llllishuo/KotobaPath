# 言路 KotobaPath

Windows / Android 日语学习应用。当前版本把“学习计划 → 场景语体学习 → 多样练习 → 间隔复习 → 本地备份”的完整学习闭环做成了可运行应用，并内置 38 个领域的种子内容。

> **内容状态**：场景与词汇为 AI 编写的样稿（`0.3.0-seed`），尚未经过日语母语审校。敬语、方言、医疗、法律、灾害等场景正式发布前必须逐条复核，不能当作权威翻译或专业建议。
>
> **数据与隐私**：见 [PRIVACY.md](../PRIVACY.md)；正式发布前检查见 [RELEASE_CHECKLIST.md](../docs/RELEASE_CHECKLIST.md)。

## 已实现

- **今日学习**：按目标、每日时长、学习日与偏好生成 4 项任务（到期复习 / 新场景 / 假名 / 单词）；显示连续天数、一周节奏、任务完成进度；提供 3 分钟快练、只练语体、听音挑战、来段对话、跟读练习。学习偏好会实际改变每日新场景、到期复习与综合挑战的题型配比：听力优先增加听音/听写，键盘输入增加回忆/听写，均衡保持混合。
- **场景库**：38 个一级领域 + 跨领域功能实验室，共 200 个场景单元；按领域、分组浏览或搜索；每个场景并排展示“礼貌/敬语路线”和“普通/随意路线”，列出对象、场合、语体说明与提示。
- **语体系统**：覆盖尊敬語、謙譲語Ⅰ、謙譲語Ⅱ（丁重語）、丁寧語、美化語，以及普通体、タメ口、书面体、方言/媒体语标签；敬语参考页提供五类敬语、7 个常用动词对照和构词规则。
- **练习**：场景语体判断、语义理解、主动回忆输入、听音辨义、整句听写、假名→读音、读音→假名、单词词义、单词假名输入、综合挑战。整句听写只播放音频与场合线索、不显示原句，支持重复播放；练习前先看场景，再写整句。每次提交即时反馈，课后汇总错题与参考答案。
- **多轮情景对话**：13 个情景、41 轮连续对话（咖啡店、餐厅过敏、药店、酒店、车站、职场请求/拒绝、租房报修、朋友邀约、家庭晚餐、误会和解、面试、邻里噪音）。支持选择回应与自由输入两种模式；自由输入按参考句字面相似度 85% 判定通过，可查看参考并继续，**不判断语义等价**；可隐藏中文做无字幕挑战；完成后记录进度。
- **口语跟读**：听范例/慢速、录音、回听、三档自评；录音只在应用临时目录保存并于离开页面时删除，不进入备份、不上传。自评不是自动发音评分；Windows 使用 MediaFoundation，Android 需要 `RECORD_AUDIO` 权限。新增实验性“语音识别检查”：用 `speech_to_text` 识别日语并与参考句做字面相似度比对，显示识别文本与相似度；不是音素级评分，需要系统日语识别服务/语言包，失败时不影响录音与自评。
- **内容审校工作流**：`../review/` 提供场景、词汇、对话审校 CSV 与说明，含 `review_status/reviewer/review_date/comment` 字段；当前全部为 `pending`，尚未经过人工审核。
- **应用内审校**：我的学习 → 内容与审核 → 本地审校模式；按场景 / 对话 / 词汇三个标签页（共 403 项）逐条标记待审/通过/需修改，填写审校人与意见、筛选统计，并导出审校 JSON（剪贴板 + 本机 `kotobapath_review.json`）。`tools/apply_review.py` 校验导出（含词汇 ID）并生成状态与摘要，未填条目保持待审。
- **假名与词汇**：平假名/片假名基本表各 46 个，浊音/半浊音各 25 个，共 142 个条目；190 个场景词汇，可按领域查看并听音。
- **间隔复习**：按学习项分别记录（场景礼貌/随意路线、假名、单词），答对后按 1/3/7/14/30 天延长，答错约 10 分钟后重现并降低等级；另有薄弱项列表。多轮对话完成情况单独记录。
- **设置与数据**：深色模式、罗马字显示、系统日语语音开关、学习目标/时长/学习日/偏好；学习进度本地保存；支持 JSON 备份导出/剪贴板复制与导入覆盖（手动迁移，非自动同步）。
- **WebDAV 云备份（实验）**：我的学习 → 数据与备份 → WebDAV 云备份；填写完整远端文件 URL、用户名与密码/应用专用密码，可测试连接、上传本机备份、下载并恢复。新增“合并并同步（推荐）”：读取远端与 ETag，按规则合并后写回；若远端在期间被另一设备修改（HTTP 412）则中止写入。密码只在当前页面使用、不保存、不进入备份；URL 与用户名会保存。合并规则是尽力而为，不是无损 CRDT；学习设置以本机为准；没有后台自动同步。
- **系统语音**：Android 使用系统 TTS，Windows 使用 SAPI；设备未安装日语语音包时降级为文字模式，不影响阅读/输入练习。
- **双端界面**：宽屏使用侧栏导航，窄屏使用底部导航；中文 + 日文混排，日文字体回退；自适应内容宽度。

## 内容覆盖

- 生活服务（10 领域）：餐饮、购物消费、交通出行、住宿、医疗健康、居住生活、政务公共服务、金融保险、快递邮政、通信与设备。
- 人际社交（9 领域）：家庭亲属、朋友同学、恋爱婚姻、邻里社区、初见寒暄与拜访赠礼、感谢道歉祝贺慰问、邀请拒绝赞美回应、冲突误解与和解、跨文化沟通。
- 学习工作（7 领域）：校园学习、职场日常、求职面试入职、商务对外与谈判、学术专业、远程协作与自由职业、社团志愿服务。
- 旅行文化（4 领域）：旅行观光、文化体验礼仪、节庆与人生仪式、兴趣娱乐运动。
- 数字媒体（4 领域）：即时通讯与预约、邮件公文通知、SNS 与在线社区、游戏动漫影视。
- 特殊语体与风险（4 领域）：新闻广告与公共信息、方言地域与社会变体、危机灾害与急救、警务法律与消费纠纷。
- 跨领域功能实验室（10 场景）：请求、拒绝、道歉、感谢、邀请、确认、许可、抱怨、协商、紧急求助。

完整内容定义见 [产品设计与开发计划](../产品设计与开发计划.md)。

## 运行与构建

前置：Flutter 3.50.x / Dart 3.14.x、Visual Studio 2022+（Windows C++ 桌面工作负载）、Android SDK 36 + Platform 35（本应用依赖的 Flutter TTS 插件需要）、NDK 28.2、JDK 17、NuGet CLI。

推荐使用根目录的自动化脚本（会设置镜像、使用项目内独立 `GRADLE_USER_HOME`，并重新生成两个安装包与校验值）：

```powershell
powershell -ExecutionPolicy Bypass -File D:\Soft\KotobaPath\tools\build_release.ps1
```

手动构建：

```powershell
$env:FLUTTER_STORAGE_BASE_URL = "https://storage.flutter-io.cn"
$env:PUB_HOSTED_URL = "https://pub.flutter-io.cn"
$env:Path = "D:\Soft\KotobaPath\tools\bin;$env:Path"   # nuget.exe 所在目录
$env:GRADLE_USER_HOME = "D:\Soft\KotobaPath\tools\gradle-home"

cd D:\Soft\KotobaPath\app
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter build windows --release
flutter build apk --release
```

说明：`pubspec.yaml` 固定 `path_provider_android: 2.2.23`，避免 2.3.x 的 JNI 原生桥额外要求 SDK CMake 3.22.1；`android/gradle.properties` 设置 `kotlin.incremental=false`，解决 Pub 缓存（C:）与项目（D:）跨盘导致的 Kotlin 增量缓存错误。构建脚本使用 `tools/gradle-init.gradle` 配置镜像仓库，不影响应用代码。

产物：

- Windows：`app\build\windows\x64\runner\Release\`（包含 `kotobapath.exe`、DLL 与 `data` 目录，需整体分发）
- Android：`app\build\app\outputs\flutter-apk\app-release.apk`

本仓库的本地 `release/` 目录由构建脚本生成，不提交到 Git（见根目录 `.gitignore`）。

## Android 发布签名

本机发布构建使用 `app/android/key.properties`（已被 Git 忽略）读取密钥信息，格式：

```properties
storePassword=...
keyPassword=...
alias=kotobapath
storeFile=signing/kotobapath-release.jks
```

`storeFile` 相对 `app/android/`。密钥文件 `app/android/signing/kotobapath-release.jks` 与 `key.properties` 都不可提交；当前本地密钥证书 DN 为 `CN=KotobaPath, OU=Learning, O=KotobaPath, L=Beijing, ST=Beijing, C=CN`，内测 APK 已使用该密钥签名。密钥丢失后无法用同一签名升级已安装应用，请项目所有者离线备份；发布应用商店前还应配置正式的 Play 上传/应用签名密钥。若新环境缺少 `key.properties`，Gradle 会回退 Debug 签名并在构建中体现。

## 语音识别依赖

口语跟读中的“语音识别检查（实验）”使用 `speech_to_text` 7.5.0。Android 主 Manifest 已声明 `RECORD_AUDIO`、`INTERNET` 权限与 `android.speech.RecognitionService` 查询（WebDAV 也需要 INTERNET）；Windows 实现仍为 beta。设备没有日语识别语言包或语音服务时，页面会给出提示并保留录音回听/自评功能；它只做字面相似度，不做音素级发音评分。

## 代码结构

```text
app/lib/
├── main.dart                 应用入口、主题
├── models.dart               内容模型、ContentRepository
├── app_state.dart            设置、计划、间隔复习、本地持久化、备份
├── exercises.dart            练习题生成与判题
├── speech_service.dart       系统 TTS 封装
├── webdav_sync.dart          WebDAV 上传/下载、鉴权与 ETag
├── backup_merge.dart         备份合并规则（非无损 CRDT）
├── pronunciation.dart        语音识别结果的字面相似度
├── common.dart               通用组件、图标、颜色、键描述
└── screens/
    ├── onboarding.dart       首次设置
    ├── shell.dart            主导航
    ├── today.dart            今日计划
    ├── library.dart          场景库 / 领域 / 场景详情
    ├── practice.dart         练习入口 / 假名表 / 敬语参考
    ├── dialogues.dart        多轮情景对话列表与对话练习
    ├── shadowing.dart        口语跟读：录音、回听与自评
    ├── review_mode.dart      应用内审校：逐条标记与导出
    ├── sync.dart             WebDAV 手动云备份/恢复
    ├── practice_session.dart 答题会话
    ├── review.dart           复习中心
    └── profile.dart          统计、设置、备份

assets/content/curriculum.json  课程种子内容
assets/content/dialogues.json   多轮情景对话（13 段 / 41 轮）
tools/content_data_a.py         领域 1–19 与全部场景/功能数据
tools/content_data_b.py         领域 20–38、词汇、假名、语法参考
tools/generate_content.py       生成 curriculum.json 并校验数量
tools/generate_dialogues.py     生成 dialogues.json 并校验每题唯一正确项
tools/export_review_queue.py     导出 review/ 审校 CSV 与说明
tools/apply_review.py            校验应用内审校 JSON 并生成摘要
test/widget_test.dart            内容完整性、判题与界面测试
```

重新生成内容：

```powershell
python D:\Soft\KotobaPath\tools\generate_content.py
```

## 测试与验证

已执行并通过：

- `flutter analyze`：No issues found
- `flutter test`：17 项测试通过（38 领域 / 200 场景 / 190 词汇 / 142 假名 / 13 段对话 41 轮、答案归一化、输入判题、整句听写、学习偏好题型组合、语音识别字面相似度、Android Manifest 网络/录音/语音查询、首次设置与五个主页面渲染、多轮对话选择/自由回答、跟读自评、审校默认待审与导出、场景与词汇审校保存、WebDAV 上传下载/ETag/If-Match、备份合并规则与页面渲染）
- `flutter build windows --release`：构建成功，zip 解压后窗口可启动
- `flutter build apk --release`：构建成功（约 49 MB，当前使用项目本地发布密钥签名；若无 `android/key.properties` 则回退 Debug 签名）
- 进度与已知差距见 [实施进度](../实施进度.md)

## 与完整计划的差距

以下是设计计划中尚未在本版本完成的部分，属于后续迭代，不应误认为已交付：

- 日语母语/教师对 200 个场景、190 个词与 13 段（41 轮）对话的逐条审校、录音与音频审核；审校工作表已生成，审核尚未完成；
- 真人录音室录音与成品音频审核；
- 语音识别字面相似度只是实验性自查，不是声学/音素级发音评分、声调或音节级反馈；当前依赖系统语音识别与日语语言包，Windows 支持仍为 beta，真机录放与识别准确率需人工验证；
- 自动语义评估、自由角色互换、意外追问与 AI 陪练（当前是固定反馈的 13 段多轮对话；自由输入只做参考句字面比对）；
- 云端账号、后台自动跨端同步、冲突询问与无损合并（当前只能手动 JSON 备份、WebDAV 整包备份/恢复与带 ETag 的尽力合并）；
- 方言/媒体语的大规模听辨包、学术/商务高级书面语课程；
- 应用商店正式签名、发布审核与多语言界面。

这些差距已在应用内“内容与审核”与首页提示中明确标注。
