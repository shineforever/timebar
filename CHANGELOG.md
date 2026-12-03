# 更新日志（Time Bar）

基于开源项目 [mxshell/BetterWorldClock](https://github.com/mxshell/BetterWorldClock)（MIT License）改造升级。

## v1.2.0-timebar（2026-12-03）

### 核心优化与新增功能
- **桌面挂件 → MacBook 灵动岛（Dynamic Island）**
  - 移除原有桌面贴底窗口，新增 `NotchIslandController` 与 `NotchShape`，自动探测物理刘海尺寸并无缝贴合顶部中央（无刘海屏自动居中贴顶）。
  - 支持**鼠标悬停自动展开**与移出防抖收起，右上角提供图钉（Pin）锁定常驻展开。
- **新增运行中应用 Logo 快捷栏（Running Apps Bar）**
  - 新增 `RunningAppsMonitor`，实时监听当前 Mac 所有已打开的图形界面应用，当前活跃应用带翠绿指示点。
  - 点击图标即可直接切换/取消隐藏对应应用，支持横向滚动与右侧 `>` 按钮翻页。
- **灵动岛视觉重构（Time Bar UI）**
  - 产品名称统一更名为 **Time Bar**，顶栏标题与刷新 / Pin / 设置按钮与物理刘海同行分列。
  - 世界时钟升级为独立双行深色圆角卡片，区分昼夜卡片底色，高亮本地城市（翠绿圆点与 `Local` 标签）与夏令时（`DST`），精简日出/日落倒计时与大号等宽时间显示。
  - 底部增加 `24H / 12H` 与 `°C / °F` 快速切换胶囊及 Open-Meteo 同步状态。
- **保留菜单栏入口与设置同步**
  - 保留顶部菜单栏地球图标与下拉面板，并在设置与右键菜单中新增灵动岛及运行中应用栏开关。
- **中文文档与 GitHub Actions 自动打包 DMG**
  - 将 `README.md` 全面中文化并补充上游开源致谢。
  - 更新 `.github/workflows/release.yml`，每次推送至 `main` 自动运行单元测试、构建通用二进制并打包上传 `.dmg`。
