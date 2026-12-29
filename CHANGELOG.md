# Changelog

本文件格式基于 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)，
版本号遵循 [Semantic Versioning](https://semver.org/lang/zh-CN/)。

## [Unreleased]

## [1.3.15] - 2026-12-29

### 定制版（shguo/tic）

- 修复：较新 macOS 下钉住日历弹窗后点击其他应用，主日历与「后续提醒」节假日列表消失，且取消钉住后点击窗外无法收起窗口的问题

## [1.3.14] - 2026-11-17

### 定制版（shguo/tic）

- 日历弹窗新增「钉住」：点标题栏右侧的图钉后，点击其他应用或桌面时弹窗不再收起；再次点菜单栏图标即可关闭，钉住状态会记住

## [1.3.13] - 2026-11-09

### 定制版（shguo/tic）

- 新增 6 套弹窗配色（设置 → 外观 → 配色）：朱砂红、青碧、黛蓝、琥珀、樱粉、紫藤，可与浅色 / 深色主题任意组合；原配色保留为「经典」
- 宜忌改为左右滚动查看完整内容，不再弹出浮层
- 上月 / 下月日期更清晰，跨月的「休 / 班」角标改为浅底彩字，与本月一眼可分
- 暗色下「后续提醒」的分隔线不再刺眼

## [1.3.12] - 2026-11-05

### 定制版（shguo/tic）

- 法定节假日 / 调休安排改为自动联网更新：国务院公布新一年放假安排后，应用会在一天内自动获取，无需再安装新版本；离线时继续使用内置数据

## [1.3.11] - 2026-11-05

### 定制版（shguo/tic）

- 新增 2027 年法定节假日与调休安排（依据国务院办公厅 2026-11-05 发布的通知）：春节 2 月 5 日至 13 日连休 9 天，1 月 31 日、2 月 14 日上班；国庆 9 月 26 日、10 月 9 日上班等

## [1.3.10] - 2026-10-26

### 定制版（shguo/tic）

- 降低后台耗电：弹窗收起后不再持续重算界面（原先常驻约 0.3–1% CPU、每秒约 78 次唤醒，现接近 0）；菜单栏显示秒时 CPU 也有所下降
- 修复：菜单栏不显示秒时，分钟数最多晚 59 秒才跳变，现在准点更新
- 切换或插拔显示器后菜单栏图标不再发虚

## [1.3.9] - 2026-10-26

### 定制版（shguo/tic）

- 节日补齐并分档：新增植树节、建党节、上巳节，以及愚人节、万圣节（10/31）、感恩节；移除微笑日、护士节、博物馆日、国际茶日、环境日。官方节日对齐《全国年节及纪念日放假办法》与 Apple「中国大陆节假日」
- 设置 → 日历 新增「显示西方节日」开关（默认开启），控制情人节、母亲节、父亲节、愚人节、万圣节、感恩节、平安夜、圣诞节
- 月历节日统一显示正式全名（元宵节、端午节、中秋节、重阳节、七夕节等）
- 修复：中秋、端午、清明及合并假期（国庆节、中秋节）首日，月历格副标题在两个名称间重复轮播
- 修复：设备时区不在东八区时日期错位——东京等地月初打开显示上个月、农历慢一天；洛杉矶等地点选日期高亮落在前一天、菜单栏下午起农历显示次日

## [1.3.8] - 2026-10-16

### 定制版（shguo/tic）

- 农历详情卡片下方显示当日「宜 / 忌」（LunarSwift 黄历数据，本地计算、不联网）：按黄历原顺序单行显示，超出一行时行尾渐隐；点击弹出完整宜忌列表，样式与年月选择弹层一致
- 设置 → 日历 新增「显示宜忌」开关（默认开启）；开启后弹窗略高，切换日期 / 月份时尺寸不变

## [1.3.7] - 2026-10-16

### 定制版（shguo/tic）

- 月历日期格按类型着色：节日 / 法定假日名红色、节气绿色、农历日灰色，节日与节气文字略加粗；农历初一改为显示月名（如「九月」「闰二月」）
- 「后续提醒」标题按类型着色：节日红、节气绿，与月历同色
- 「后续提醒」改为可滚动：列出 90 天内的全部节日 / 节气，且至少最近 3 条（原先只显示最近 3 条），可见区域仍为 3 行、弹窗尺寸不变，不显示滚动条；换选中日期时回到顶部
- 「后续提醒」日期统一为「公历 | 农历 | 星期」（如「10月18日 | 九月初九 | 周日」）：原先公历节日只写公历、农历节日与节气只写农历，看不出公历日期
- 「显示标注圆点」默认关闭（颜色已能区分，仍可在设置 → 日历中打开）

## [1.3.6] - 2026-10-16

### 定制版（shguo/tic）

- 日历弹窗各区块尺寸全部固定，弹窗总高恒为 735pt，切换月份时窗口与内容都不再变化（数字滚动等动画保留）：
  - 月历固定 6 行，按常见日历惯例用上月 / 下月日期补齐首尾，淡色显示，点击跳到该月并选中
  - 「后续提醒」固定 3 行高
  - 标题月份改为等宽数字、按两位数宽度靠右对齐，「月」字、年份与标签位置固定
  - 「N天后」胶囊按三位数等宽预留宽度，「5天后」与「123天后」同宽
  - 「放假安排待更新」由整行横幅改为标题行末尾的图标，悬停显示全文

### Fixed

- 检查更新报「GitHub API 请求过于频繁」：匿名 API 每 IP 每小时仅 60 次，公司 / 校园网等共享出口很容易耗尽。限流时改为请求网页端 `/releases/latest` 跳转获取最新版本（不计入 API 额度）；只有 429 或剩余额度为 0 的 403 才判定为限流，仍失败时提示具体可重试时间
- 切换月份时日历弹窗抖动：窗口一步变到新高度，而网格、后续提醒仍在 0.18 秒过渡中滑动并与上个月叠影。现在这类决定布局的内容不做过渡、与窗口同帧换到位；月份、年份、农历等数字滚动保留
- 切换月份时日历弹窗肉眼可见地下跳再弹回（跨年出现「放假安排待更新」横幅时最明显，持续约 0.18 秒）：原先由系统在内容更新后才推算窗口尺寸，两者差一两帧，期间内容在窗口里居中错位；横幅又随数字动画慢慢展开。现在弹窗高度由 `CalendarPopoverLayout.popoverHeight` 直接算出，内容显式定高并贴顶，`PopoverWindowSizer` 在同一次视图更新里同步设置窗口尺寸（上边缘不动）；横幅改按网格年份判断、与网格一起一步到位；收起弹窗时即回到今天，下次打开不再先闪出上次的高度。移除事后挪窗口的 `MenuBarPopoverWindowAnchor`

## [1.3.5] - 2026-10-15

### Fixed

- App 图标圆角裁切过多，外圈光影过渡被裁掉：改为整图不放大缩进模板区域，蒙版贴合源图自身圆角（普通圆角 r≈204px），仅去掉四角白底

## [1.3.4] - 2026-10-15

### Fixed

- 启动台 / 程序坞中 App 图标显示为直角方块：图标集各尺寸原为无透明通道的满版方图，macOS 不会自动裁圆角。现按 Apple macOS 图标模板（824×824 连续圆角 + 透明四角 + 投影）重新生成，生成脚本见 `scripts/make-app-icon.swift`

## [1.3.3] - 2026-10-15

### 定制版（shguo/tic）

- 本仓库为 [NicCraver/tic](https://github.com/NicCraver/tic) 的定制分支：`main` 跟随上游，`custom` 为发布线
- 检查更新 / DMG 下载白名单 / 关于页链接改为指向 `shguo/tic`（`TrustedDownloadPolicy.repoOwner` 单一来源）
- 状态栏图标改为自绘日历页（`MenuBarCalendarIcon`）：造型取自 App 图标（页眉 + 装订环），显示当天日期，尺寸 18×18，替代偏小的 SF Symbol `calendar.circle.fill`；设置页预览同步

### Fixed

- 切换到行数不同的月份（5 行 ↔ 6 行）时弹窗被移到屏幕外：`MenuBarPopoverWindowAnchor` 在窗口 frame 仍为 `.zero` 时记录了顶边锚点 0，现只在窗口拥有落在屏幕上的有效 frame 时记录锚点，并兜底不把窗口挪出所有屏幕
- 菜单栏设为仅显示图标时，状态栏却显示「Tic」：旧版迁移写入的排序缺少图标块，读取时现会补全；仅启用图标时不再用「Tic」兜底文字

## [1.3.2] - 2026-07-10

### Fixed

- 重新打开日历弹窗时回到今天，不再残留上次选中的日期（[#2](https://github.com/NicCraver/tic/issues/2)）

## [1.3.1] - 2026-06-24

### Added

- 恢复应用内 DMG 自动下载：`UpdateAvailableView`、`UpdateDownloadManager`、`TrustedDownloadPolicy`
- 更新下载安全策略单元测试（域名白名单、CDN 重定向、路径穿越）

### Changed

- 发现新版本后自动下载 DMG、显示进度并在完成后打开安装镜像（不再跳转浏览器）
- 保留每日 10:00 自动检查、启动补检与「稍后不再提醒」逻辑

## [1.3.0] - 2026-06-24

### Added

- `CONTRIBUTING.md`、`SECURITY.md`、Issue / PR 模板
- `docs/images/` 截图目录占位与拍摄清单（README 截图引用就位）
- 日历弹窗与设置页提示「当前查看年份缺少内置法定调休数据」（如翻到 2027 年时）
- CI 节假日数据哨兵 `holiday-data-check.yml`：上游已发布次年数据而仓库未内置时自动开 Issue 提醒
- 单元测试覆盖 `UpdateService`（解析 / 限流）、`MenuBarDisplayComposer`（文案拼装）与 `HolidayStore`（覆盖年份）

### Changed

- 预编译 Release 改为 **Universal**（Apple Silicon + Intel）；CI 显式构建双架构并以 `lipo` 校验
- 清理 `project.yml` 无效的 `ONLY_ACTIVE_ARCH_Release`，改用合法的 `configs.Release.ONLY_ACTIVE_ARCH`
- README 面向用户重写：功能亮点、隐私、已知限制、快捷键表；截图引用就位
- **离线优先**：移除节假日联网刷新与应用内 DMG 下载；调休数据仅读 App 内置 JSON，随发版更新
- **检查更新**：改为查询 GitHub Releases 后在浏览器下载（不再应用内下载）；每天本地 10:00 自动检查并弹窗提醒，启动时补检；点「稍后」则同一版本不再重复提醒

### Removed

- 设置「自动更新节假日数据」开关
- `UpdateAvailableView`、`UpdateDownloadManager`、`TrustedDownloadPolicy` 及应用内下载安全策略

## [1.2.6] - 2026-06-11

### Fixed

- 修复应用内更新下载失败：允许 GitHub CDN（`release-assets.githubusercontent.com`）重定向，并修正 DMG 文件大小编读

## [1.2.5] - 2026-06-10

### Added

- 更新下载安全策略：DMG URL 域名白名单、文件名与版本校验、重定向拦截、落盘路径与体积限制
- 节假日联网数据 pin 固定 commit，响应大小与年份校验
- 文档 [`docs/app-update.md`](docs/app-update.md) 记录应用内更新方案与安全策略

### Changed

- 启动时菜单栏弹窗窗口配置去重，减少重复处理
- 日志由 `print` 改为 `os.Logger`

## [1.2.4] - 2026-06-10

### Changed

- 测试版本：用于验证 v1.2.3 应用内下载更新能否发现新版本并完成安装

## [1.2.3] - 2026-06-10

### Added

- 应用内下载更新：发现新版本后自动下载 DMG 并显示进度，完成后自动打开安装镜像（不再跳转浏览器）
- 检查更新时显示加载浮层；更新说明 Markdown 格式化展示

### Changed

- 关于页使用真实应用图标
- 新用户默认开启「登录时启动」

## [1.2.2] - 2026-06-10

### Changed

- 日历弹窗头部移除颜色模式快捷切换，避免月份标题被挤压；外观请在设置中调整

## [1.2.1] - 2026-06-10

### Changed

- 测试版本：用于验证 1.2.0 应用内「检查更新」能否发现新版本

## [1.2.0] - 2026-06-10

### Added

- 设置「关于」与应用菜单「检查更新…」：通过 GitHub Releases API 检测新版本并下载 DMG
- 启动后每 24 小时自动静默检查更新（有新版本时提示）
- Agent 开发流程：`restart-dev.sh` 与 Cursor hooks 支持改代码后自动编译重启

### Changed

- 日历弹窗高度随月历行数自适应，切换月份时保持菜单栏顶边锚定

## [1.1.1] - 2026-06-04

### Changed

- GitHub Release 改为 DMG 分发，镜像内含「应用程序」快捷方式便于拖放安装
- Release 构建增加 ad-hoc 整包签名；README 补充 Gatekeeper「已损坏」说明
- 应用图标资源更新（不透明 1024 母版）

## [1.1.0] - 2026-06-02

### Added

- 日历弹出层 UI 重构（月历网格、节假日/节气/休班标注）
- 法定节假日联网刷新（holiday-cn）与农历/公历节日推算
- 设置窗口改为 AppKit 侧栏（`NSSplitViewController` + source list）
- 弹层头部月份导航：上个月 / 今天 / 下个月
- 非「今天」视图时显示距下一法定休首日的倒计时胶囊

### Changed

- 应用图标更新为玻璃拟态日历风格
- 设置详情页标题置顶，分组采用圆角卡片样式

### Fixed

- 统一东八区时区处理，修复日柱库算与日历数据层若干缺陷

## [1.0.0] - 2026-05-28

### Added

- 菜单栏模块化日期/农历/时间显示
- 农历日历弹窗（节假日、节气、休班）
- 设置页：通用、外观、菜单栏、日历、快捷键、关于
- 登录时自动启动
- macOS 应用图标

[Unreleased]: https://github.com/shguo/tic/compare/v1.3.15...HEAD
[1.3.15]: https://github.com/shguo/tic/compare/v1.3.14...v1.3.15
[1.3.14]: https://github.com/shguo/tic/compare/v1.3.13...v1.3.14
[1.3.13]: https://github.com/shguo/tic/compare/v1.3.12...v1.3.13
[1.3.12]: https://github.com/shguo/tic/compare/v1.3.11...v1.3.12
[1.3.11]: https://github.com/shguo/tic/compare/v1.3.10...v1.3.11
[1.3.10]: https://github.com/shguo/tic/compare/v1.3.9...v1.3.10
[1.3.9]: https://github.com/shguo/tic/compare/v1.3.8...v1.3.9
[1.3.8]: https://github.com/shguo/tic/compare/v1.3.7...v1.3.8
[1.3.7]: https://github.com/shguo/tic/compare/v1.3.6...v1.3.7
[1.3.6]: https://github.com/shguo/tic/compare/v1.3.5...v1.3.6
[1.3.5]: https://github.com/shguo/tic/compare/v1.3.4...v1.3.5
[1.3.4]: https://github.com/shguo/tic/compare/v1.3.3...v1.3.4
[1.3.3]: https://github.com/shguo/tic/compare/v1.3.2...v1.3.3
[1.3.2]: https://github.com/NicCraver/tic/compare/v1.3.1...v1.3.2
[1.3.1]: https://github.com/NicCraver/tic/compare/v1.3.0...v1.3.1
[1.3.0]: https://github.com/NicCraver/tic/compare/v1.2.6...v1.3.0
[1.2.6]: https://github.com/NicCraver/tic/compare/v1.2.5...v1.2.6
[1.2.5]: https://github.com/NicCraver/tic/compare/v1.2.4...v1.2.5
[1.2.4]: https://github.com/NicCraver/tic/compare/v1.2.3...v1.2.4
[1.2.3]: https://github.com/NicCraver/tic/compare/v1.2.2...v1.2.3
[1.2.2]: https://github.com/NicCraver/tic/compare/v1.2.1...v1.2.2
[1.2.1]: https://github.com/NicCraver/tic/compare/v1.2.0...v1.2.1
[1.2.0]: https://github.com/NicCraver/tic/compare/v1.1.1...v1.2.0
[1.1.1]: https://github.com/NicCraver/tic/compare/v1.1.0...v1.1.1
[1.1.0]: https://github.com/NicCraver/tic/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/NicCraver/tic/releases/tag/v1.0.0
