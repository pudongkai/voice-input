# VoiceInput — 适用于所有编辑器、终端等的语音输入

按住 **右 Option（⌥）** 说话，松开后自动把语音转成文字并输入到当前终端窗口。
对任何编辑器或聊天框都通用。

官网：<https://pudongkai.github.io/voice-input/>

- 原生 macOS 菜单栏 App，Swift 编写，无 Node / Python 依赖
- 使用 Apple 系统语音识别，**免费、无需 API Key**
- 默认优先使用**设备端识别**，语音不出本机
- 中文（`zh-CN`）为主，中英混说可用；技术词可通过 `contextualStrings` 增强

> 为什么不做成插件：插件运行在各自的进程里，
> 既拿不到麦克风，也无法向终端模拟键盘输入。系统级菜单栏工具才是正确架构，
> 而且一次做好，两边都能用。

## 快速开始

```bash
cd voice-input
./install.sh
```

安装到 `/Applications/VoiceInput.app` 并启动。

### 首次授权（重要）

按菜单栏的麦克风图标，逐项授权：

1. **麦克风** — 录音
2. **语音识别** — 把录音转成文字
3. **辅助功能**（macOS 27 起叫「系统与 App 保护覆盖」）— 监听右 Option 快捷键，并把文字粘贴进当前窗口

安装后首次从「应用程序」目录启动时，会自动加入登录项（开机启动）；不想开机启动的话，
在菜单里点一下「开机启动」取消勾选即可关闭，之后不会再自动打开。

想用**完全离线**的设备端识别，还需要下载中文语言包：

系统设置 → 键盘 → 听写 → 开启听写并添加「中文（普通话）」，
等语言包下载完成。菜单里「设备端识别」不再显示“语言包未下载”即表示可用。
语言包没下载时，程序会自动退回 Apple 在线识别，功能不受影响，但音频会发送给 Apple。

授权后如果快捷键没反应，退出 App 再打开一次（macOS 的权限对进程生效）。

系统设置路径：

- 隐私与安全性 → 麦克风
- 隐私与安全性 → 语音识别
- 隐私与安全性 → 辅助功能（macOS 27 起改名为「系统与 App 保护覆盖」，打开 VoiceInput 后选择「控制整台 Mac 和所有 App」；新的「无障碍」页只给读屏等无障碍 App 用，不在那里授权）

## 使用

1. 光标停在任意输入框里
2. 按住 **右 Option**，看到底部“正在聆听…”后说话
3. 松开，文字自动出现在输入框
4. 按回车发送

说明：

- 按住时间太短（<0.35s）不会触发，避免误触
- 按住右 Option 时按了别的键（例如 `Option+方向键`），本次录音自动取消，不影响原快捷键
- 录音中按 `Esc` 取消
- 单次最长 60 秒（Apple 语音识别的限制），超时会自动结束并输入已识别内容

悬浮窗外观可以在菜单栏里直接调：点菜单栏 🎤 →「悬浮窗透明度」，拖动滑块即可实时预览。
范围 0.30 ~ 1.0，越小越透明；不需要重新编译。

## 剪贴板历史

自动记住最近复制过的文字和图片（包括 `⌃⌘⇧4` 截到剪贴板的截图），之后可以再选出来粘贴：

- 按 `⇧⌘V`，在鼠标附近弹出历史列表：`↑` `↓` 选择，回车粘贴到当前窗口，数字键 `1`–`9` 直接粘贴对应的那条，`Esc` 关闭
- 也可以点菜单栏 🎤 →「剪贴板历史」，点其中一条直接粘贴
- 记几条在同一个子菜单的「记忆条数」里选（10 / 20 / 50 / 100），默认 20 条
- 历史只保存在内存里，退出 App 后清空；密码管理器标记为“机密”的内容不会记录
- 不需要的话，在子菜单里取消「开启剪贴板历史」，`⇧⌘V` 也会还给其他应用

## 界面语言

界面默认跟随系统语言：系统首选语言是中文时显示中文，其他语言显示英文。
也可以点菜单栏 🎤 →「界面语言」固定选「中文」或「English」，立即生效。

## 配置

配置文件：`~/.config/voice-input/config.json`（第一次启动自动生成）。
菜单里点「打开配置文件」或「重新加载配置」。修改后选「重新加载配置」即可生效。

```jsonc
{
  "locale": "zh-CN",              // 识别语言，英文为主可改 en-US
  "insertMethod": "type",         // type = 模拟键盘输入（默认，不碰剪贴板）；paste = 粘贴，文字同时留在剪贴板
  "restoreClipboard": false,      // true = 粘贴后恢复原剪贴板；false = 保留识别文字
  "onDeviceRecognition": true,    // 优先设备端识别；false 则允许使用 Apple 在线识别
  "maxRecordingSeconds": 60,      // 单次录音上限
  "minHoldSeconds": 0.35,         // 最短按住时间，防误触
  "playFeedbackSound": true,      // 开始/结束提示音
  "showHUD": true,                // 底部悬浮提示
  "hudOpacity": 0.45,             // 悬浮窗蒙层不透明度，0.30 ~ 1.0，越小越透明
  "contextualStrings": ["插件", "终端"],
  "clipboardHistoryEnabled": true,  // 剪贴板历史，⇧⌘V 打开
  "clipboardHistorySize": 20,        // 记住最近几条，1 ~ 200
  "autoCheckUpdates": true,          // 自动检查 GitHub 上的新版本
  "uiLanguage": "system",           // 界面语言：system 跟随系统，zh 中文，en 英文
}
```

### 识别不准怎么办

- 在 `contextualStrings` 里加上你常用的项目名、框架名、人名
- 说话时中英混用没问题，但整句语言切换太多会掉准确率
- 如果设备端模型不可用，把 `onDeviceRecognition` 设为 `false`，改用 Apple 在线识别
- 对技术术语要求更高时，可以后续接入云端 Whisper 兼容接口（见下）

## 开机启动

菜单里勾选「开机启动」。若显示“需在系统设置中批准”，到
系统设置 → 通用 → 登录项 中允许 `VoiceInput`。

## 常见问题

**按右 Option 没反应**

- 确认「辅助功能」（macOS 27 起为「系统与 App 保护覆盖」）已授权，且授权后重启过 App
- 某些键盘改键工具（Karabiner 等）可能映射了右 Option，需要放行或换键
- 菜单栏图标变红才代表正在录音

**提示“Siri and Dictation are disabled”**

- 系统的「Siri」和「听写」都关着时，Apple 语音识别会直接拒绝请求（本机识别和在线识别都一样）
- 到 系统设置 → 键盘 → 听写 打开听写；出现这个错误时 App 会自动打开这个设置页（每次运行只打开一次）

**菜单显示“设备端识别（语言包未下载）”**

- 到 系统设置 → 键盘 → 听写 开启听写并添加中文，等语言包下载完
- 未下载时自动使用 Apple 在线识别，需要联网
- 也可以用 `"onDeviceRecognition": false` 明确使用在线识别

**有“正在聆听”但松开后没输入**

- 确认「辅助功能」（macOS 27 起为「系统与 App 保护覆盖」）已授权，两种输入方式都依赖它
- 个别应用对模拟键盘输入支持不好，试试菜单里把输入方式切成「粘贴」
- 查看日志：`~/Library/Logs/VoiceInput.log`

**剪贴板内容变了**

- 默认的「模拟键盘输入」不碰剪贴板；只有「粘贴」方式会把识别出的文字复制到剪贴板，方便再次粘贴
- 不想剪贴板被改动，把输入方式切回「模拟键盘输入」；或者设 `"restoreClipboard": true`，粘贴后恢复原来的内容

**重新编译后权限失效**

- ad-hoc 签名在每次重新编译后会变化，macOS 可能要求重新授权
- 点菜单里的「辅助功能：未授权」（macOS 27 上显示为「系统与 App 保护覆盖：未授权」），会自动清理旧记录并打开系统设置，重新把 VoiceInput 的开关打开即可
- 仍然不行就把列表里的旧 VoiceInput 用 `-` 删掉，再 `+` 添加 `/Applications/VoiceInput.app`



- 能。这是系统级输入工具，与具体 CLI 无关；只要光标在任意输入框里就能用

## 开发

```
Sources/
  main.swift           程序入口
  AppDelegate.swift    菜单栏、状态机、菜单
  HotkeyMonitor.swift  全局右 Option 按住/松开监听
  SpeechSession.swift  录音 + Apple 语音识别
  TextInjector.swift   剪贴板粘贴 / Unicode 键盘事件
  ClipboardHistory.swift  剪贴板历史记录（文字、图片）
  ClipboardPanel.swift    ⇧⌘V 弹出的历史选择面板
  GlobalShortcut.swift    系统级快捷键注册
  Updater.swift           版本比较、GitHub 发布查询、下载与安装
  UpdateController.swift  定时检查更新和相关菜单项
  HUD.swift            底部悬浮提示
  Config.swift         配置文件
  Permissions.swift    权限状态与授权
  Log.swift            日志
tools/
  make_icon.swift      生成 App 图标
  安装说明.txt          随安装包分发的说明
```

```bash
./build.sh      # 通用二进制（arm64 + x86_64），构建到 build/VoiceInput.app
./install.sh    # 构建 + 安装到 /Applications + 启动
./package.sh    # 构建并生成 dist/VoiceInput-<版本>.dmg 和 .zip（分发用）
```

`package.sh` 会生成：

- `dist/VoiceInput-1.3.1.dmg`：App + Applications 快捷方式 + 中文安装说明
- `dist/VoiceInput.dmg`：同一个 DMG 的固定文件名副本，网站下载和 App 内更新用的就是它
- `dist/VoiceInput-1.3.1.zip`：只含 App，适合直接传文件

### 发版

App 通过 GitHub Releases 检查更新，只认 `v1.2.0` 这种格式的标签。每次发版：

1. 改 `Resources/Info.plist`：`CFBundleShortVersionString` 改成新版本号，`CFBundleVersion`（构建号）加 1，提交并推送到 main
2. 在 GitHub 的 Actions 页面选「Release macOS app」→「Run workflow」，可以填发布说明（留空按提交记录自动生成），或勾选只建草稿
3. CI 在 macOS 上运行 `./package.sh`，创建标签 `v<版本>` 的发布并标记为 Latest，上传 `VoiceInput.dmg`、`VoiceInput-<版本>.dmg` 和 `.zip`；标签已存在时直接失败

也可以在本地手动发：`./package.sh` 会额外生成固定文件名的 `dist/VoiceInput.dmg`，发布时必须上传这个文件。

网站的下载链接是 `releases/latest/download/VoiceInput.dmg`，会自动指向最新发布里的同名文件，发版后不用改网站。

App 启动 15 秒后和之后每 24 小时检查一次；菜单里有「检查更新…」和「自动检查更新」开关。
点「更新到 vX」会下载安装包，在「应用程序」文件夹里运行时自动替换并重启；其他位置运行时只下载并打开 DMG。
由于是 ad-hoc 签名，更新后需要重新打开一次辅助功能（macOS 27 起为「系统与 App 保护覆盖」）开关（新版本首次启动会自动清理旧条目并提示）。

注意：当前使用 ad-hoc 签名，没有 Apple 公证。其他人第一次打开需要右键 →「打开」，
或在终端执行 `xattr -dr com.apple.quarantine /Applications/VoiceInput.app`。
要做到双击无提示安装，需要 Apple Developer ID 证书签名并公证。

## 后续可加

- 朗读 AI 回复（TTS）：需要按工具对接输出流，可通过 HTTP API/事件订阅，

- 云端识别：OpenAI 兼容的 `/audio/transcriptions`（OpenAI、硅基流动、Groq 等），
  适合对技术术语和中英混说准确率要求更高的场景
- 自定义快捷键、双击 Fn 切换模式、识别历史

## 打赏

觉得好用？请作者喝杯咖啡。VoiceInput 永久免费，打赏完全自愿，金额随意。

<table>
  <tr>
    <td align="center"><b>微信</b></td>
    <td align="center"><b>支付宝</b></td>
  </tr>
  <tr>
    <td align="center"><img src="site/assets/donate-wechat.png" alt="微信收款码" width="220" /></td>
    <td align="center"><img src="site/assets/donate-alipay.png" alt="支付宝收款码" width="220" /></td>
  </tr>
  <tr>
    <td align="center">打开微信「扫一扫」</td>
    <td align="center">打开支付宝「扫一扫」</td>
  </tr>
</table>

收款人：Eoccc（**凯）
