# 言路 KotobaPath 隐私说明

**生效日期：** 2026-12-25  
**适用版本：** v1.0.0-test 及之后的测试构建  
**开发者：** KotobaPath 项目（GitHub：llllishuo）  
**联系方式：** 请通过 [GitHub Issues](https://github.com/llllishuo/KotobaPath/issues) 联系。

本说明说明应用如何处理学习数据、麦克风录音、语音识别与可选的 WebDAV 备份。当前版本没有账号体系、广告、分析埋点、崩溃上报或开发者云端账户。

## 1. 默认保存在本机的数据

以下数据默认只保存在你的设备上（应用数据目录中的 `kotobapath_state.json`）：

- 学习目标、每日时长、学习日、学习偏好、外观与语音设置
- 场景/假名/单词的答题进度、间隔复习到期时间、收藏
- 多轮情景对话完成记录、跟读自评
- 学习日志、答题计数
- 内容审校人名称、审校状态与意见
- 本地备份文件的路径记录

开发者不会自动收到这些数据。你可以通过“我的学习 → 数据与备份”导出 JSON 备份并自行保存。

## 2. 麦克风录音

口语跟读页使用麦克风录制你的跟读音频：

- 录音只写入应用临时/应用数据目录中的 `recordings` 目录
- 离开跟读页时删除本次录音
- 录音不进入学习备份，也不会上传到开发者服务器
- 如果应用异常退出、系统回收进程等导致清理未执行，录音可能残留在应用数据目录；卸载应用或清除应用数据会删除它

## 3. 语音识别与系统语音

- **语音识别检查（实验）** 调用设备提供的语音识别服务（Android 的 RecognitionService，Windows 的语音识别 API）。音频可能由操作系统或系统选择的语音服务/第三方识别服务处理，具体取决于设备设置与所装服务。
- **TTS 朗读** 调用系统语音合成服务。
- 应用不保存识别出的文本到学习记录；识别结果只用于当前页面的字面相似度显示。
- 识别服务可能使用网络；设备没有日语语音包或服务不可用时，应用会提示，麦克风录音回听和自评仍可使用。
- 开发者不运营也不接收这些语音服务的处理结果。

## 4. 可选的 WebDAV 云备份

如果你在“WebDAV 云备份（实验）”中填写 URL 与凭据：

- 应用会把你的备份 JSON 发送到你指定的 WebDAV 服务器
- 远端地址与用户名保存在本机设置中
- 密码/应用专用密码只在当前页面内存中使用，不保存、不写日志、不进入备份
- 数据由你选择的服务器提供者存储和处理，适用其隐私政策；开发者不接收该数据
- 手动“上传备份”会覆盖远端文件；“合并并同步”会按应用内规则合并后写回；应用不提供后台自动同步
- 没有开发者账户，也不需要登录开发者服务

## 5. 权限

Android 当前声明：

- `android.permission.RECORD_AUDIO`：口语录音与语音识别
- `android.permission.INTERNET`：WebDAV 备份与系统语音识别所需的网络访问

应用不请求位置、联系人、相机、短信、通话记录、已安装应用列表等权限。Android 还声明系统 TTS 与语音识别服务的查询（`queries`），用于发现设备上的语音服务。

Windows 桌面版通过系统媒体与语音 API 使用麦克风/语音服务；联网仅在 WebDAV 操作与系统语音识别需要时发生。

## 6. 内容与免责声明

应用内日语内容为 AI 编写的种子样稿，可能包含错误，尚未完成日语教师或母语编辑的逐条审核。医疗、用药、法律、灾害、诈骗、消费合同等场景不构成专业建议。内容审校与学习记录不会自动上传；如你导出审校文件并主动分享，则按你的分享行为处理。

## 7. 数据删除

- 卸载应用或清除应用数据会删除本机学习数据、设置与残留录音
- 已导出的 JSON 备份由你自行保管和删除
- 已上传到 WebDAV 的备份需要你在自己的服务器上删除
- 应用没有开发者账户，因此不存在需要向开发者申请注销的云端账户

## 8. 变更

如未来加入账号、云同步、崩溃分析等功能，本说明会更新并在应用中给出提示；在生效前不会把现有本地数据自动上传到开发者服务。

---

## English summary

KotobaPath stores learning progress and settings locally by default. Microphone recordings are temporary and deleted when leaving the shadowing page; they are not backed up or sent to the developer. Optional speech recognition and TTS use the operating system's speech services and may involve the device's chosen provider. Optional WebDAV backup sends your backup JSON to a server you configure; the password is kept only in memory for the current page. The app has no developer account, ads, analytics, or crash reporting. Contact: GitHub Issues.
