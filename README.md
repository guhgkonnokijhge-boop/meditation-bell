# Meditation Bell — 上架清单

练手首作：承接已停更 5 年的 Mindfulness Bell 存量用户。$1.99 买断，无广告无订阅无内购。
工程类型：标准 .xcodeproj（Xcode 16+ 同步文件夹结构），双击 `MeditationBell.xcodeproj` 打开。
本机 Linux 无法编译，以下代码未经编译验证，首次在 Xcode 打开时如有报错，把报错发回即可修。

## 已备好（不用你做）
- [x] 完整 SwiftUI 源码（iOS 16+）：间隔铃/开始结束铃/3 种铃声/音量/振动/屏幕常亮
- [x] 锁屏可靠性双保险：后台音频模式（Info.plist 已声明）+ 本地通知备份铃
- [x] 3 种合成铃声 wav（寺庙钟/颂钵/碰铃，基频+泛音指数衰减）
- [x] App 图标 1024x1024（已放入 Assets.xcassets）
- [x] ASO 文案中英双版 + 截图文案（见 ASO.md）

## 必须你本人做（按顺序）
1. **苹果开发者账号**：developer.apple.com → Enroll，$99/年，需本人身份+付款。审核 1-2 天。
2. **Mac + Xcode**：App Store 免费装 Xcode（需 macOS 较新版本）。没有 Mac 的话：借一台，或用云 Mac（如 MacStadium/MacinCloud 按月），练手不建议长期租。
3. **打开工程改签名**：双击 .xcodeproj → 左侧选 MeditationBell target → Signing & Capabilities → Team 选你的开发者账号；Bundle Identifier 把 `com.example.meditationbell` 改成你自己的（如 `com.你的名字.meditationbell`，全网唯一）。
4. **真机测试**：USB 连 iPhone，顶部设备选你的手机，点 ▶ 运行。重点测：锁屏后间隔铃响不响、静音开关下响不响（设计为响）。首次运行会弹通知权限，点允许。
5. **Archive 上传**：顶部设备选 "Any iOS Device (arm64)" → 菜单 Product → Archive → 完成后 Organizer 里点 Distribute App → App Store Connect → Upload，一路默认。
6. **App Store Connect 填资料**：appstoreconnect.apple.com → 我的 App → + 新建 App（平台 iOS、名称 Meditation Bell Timer、Bundle ID 选刚上传的、SKU 随便填如 meditationbell1）→ 价格选 $1.99（Tier）→ 填 ASO.md 的副标题/关键词/描述 → 上传截图（模拟器 Cmd+S，6.9" 一组即可）→ 年龄分级全选"无" → 隐私：选"不收集数据"（本 App 确实不收集）→ 选刚上传的构建版本 → 提交审核。
7. **审核注意点**：
   - 后台音频模式：审核备注里写明 "Background audio is used so meditation interval bells ring while the screen is locked during a session." 这是正当用途，一般可过。
   - 名称别用 "Mindfulness Bell"（竞品名，商标风险），我们已用 Meditation Bell Timer。
   - 截图和描述别提竞品名、别写"替代 XX"（ASO 描述里是泛指，可以）。
   - 审核通常 1-3 天，被拒看 Resolution Center 原因发我，我改代码/文案。

## 上架后
- 盯前几条评价，差评 24 小时内回复（App Store Connect 可回）。
- 数据看 App Store Connect → 分析：下载量、搜索词。跑通后做照片压缩主力（见 ../report-2026-12-20.md）。

## 无 Mac 路线（Codemagic 云构建，推荐）

没有 Mac 就用 Codemagic 在云端 Mac 上编译+签名+上传，全程网页操作，不用装 Xcode。免费额度每月 500 分钟 macOS 构建，本 App 一次构建约 5-10 分钟，练手够用。配置文件已备好：`codemagic.yaml`（构建后自动上传 TestFlight）。

前置：苹果开发者账号已开通（上文第 1 步），且在 App Store Connect 里已建好 App 记录、定好 Bundle ID（上文第 6 步可提前做，构建版本先空着）。

1. **代码放 GitHub**：把本目录推到你的 GitHub 仓库（私有仓库即可）。`codemagic.yaml` 必须在仓库根目录——如果仓库根不是本目录，把 yaml 移到根目录并改里面 `XCODE_PROJECT` 路径。
2. **注册 Codemagic**：codemagic.io → Sign up with GitHub → 授权访问该仓库 → Add application 选这个仓库，选 codemagic.yaml 配置方式。
3. **生成 App Store Connect API key**：appstoreconnect.apple.com → 用户和访问 → 集成 → App Store Connect API → 生成 API 密钥（角色选 App Manager），下载 `.p8` 文件（只能下一次，存好），记下页面上的 Issuer ID 和 Key ID。
   - ⚠️ `.p8` 是私钥：不要提交进 GitHub、不要发聊天里，只在下一步填进 Codemagic 后台。
4. **在 Codemagic 添加集成**：Codemagic 后台 → Teams → 你的团队 → Integrations → App Store Connect → Add key，填 Issuer ID、Key ID，上传 `.p8`，名字起 `codemagic-asc-api-key`（与 codemagic.yaml 里一致，改名就同步改 yaml）。
5. **改两处占位**：codemagic.yaml 里 `BUNDLE_ID` 改成你定的 Bundle ID（与 App Store Connect 建 App 时一致，如 `com.你的名字.meditationbell`）。
6. **触发构建**：Codemagic 里选仓库 → Start new build → 选 workflow「Meditation Bell iOS Release」→ 开始。构建日志能看到编译/签名/上传每一步，报错把日志发我修。
7. **查 TestFlight**：构建成功后约 10-30 分钟，App Store Connect → 你的 App → TestFlight 里出现构建版本（先过苹果的出口合规问答，选"不使用加密"即可）。iPhone 装 TestFlight App，用同一 Apple ID 登录即可安装真机测试：重点测锁屏间隔铃、静音开关下铃声。
8. **正式上架**：TestFlight 测好后，回 App Store Connect 填完资料（价格 $1.99、ASO 文案、截图、隐私"不收集数据"），选这个构建版本提交审核。截图没有 Mac 也能做：让我生成模拟器尺寸的宣传图，或真机截图裁切。

注意：签名证书和描述文件由 Codemagic 用 API key 自动生成，不用手动管。以后每次改代码推 GitHub，在 Codemagic 点一次构建即可，build number 自动递增。
