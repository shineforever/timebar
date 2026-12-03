<img src="docs/timebar-logo.png" alt="Time Bar Logo" width="128" align="right">

# Time Bar

**简体中文** | [English](README.en.md)

一款面向 macOS 顶部刘海（**灵动岛 Dynamic Island**）与菜单栏的世界时钟及运行中应用快捷切换工具，让你无需离开当前窗口即可一眼掌握全球时间、天气、日出日落，并快速切换正在运行的 Mac 应用。

> 本项目基于开源项目 **[mxshell/BetterWorldClock](https://github.com/mxshell/BetterWorldClock)**（MIT License）二次开发改造，将原有的桌面挂件形态重构为贴合 MacBook 物理刘海的灵动岛体验，并新增运行中应用图标栏与中英双语支持。

<p align="center">
  <img src="docs/preview-timebar.png" alt="Time Bar 灵动岛收起态与展开态预览" width="520">
</p>

## 核心功能

- **MacBook 灵动岛（Dynamic Island）**
  - **收起态**：无缝贴合 MacBook 顶部物理刘海（无刘海屏自动居中贴顶），左右翼实时显示关注城市与本地时间、昼夜图标及状态指示点。
  - **悬停展开**：鼠标移入顶部刘海区域自动平滑展开（支持点击右上角图钉 **Pin** 锁定常驻展开）。
- **运行中应用快捷栏（Running Apps Bar）**
  - 实时展示当前 Mac 中所有已打开的图形界面应用 Logo，当前活跃应用带翠绿指示点。
  - **点击图标即可直接切换应用**，支持横向滑动或点击右侧 `>` 按钮翻页浏览更多应用。
- **世界时钟卡片（2–10 个城市）**
  - 按 UTC 偏移从西向东自动排序，左侧竖排显示 UTC 偏移；若未包含 UTC+0 城市则自动补入 `UTC` 行。
  - 独立深色昼夜卡片：清晰区分白天与夜晚城市；本地城市以翠绿圆点与 `Local` 标识高亮，夏令时城市显示 `DST` 标签。
  - **实时天气与日出日落倒计时**：展示当前天气图标与温度（`°C` / `°F`），以及距离下次日出（`↑`）或日落（`↓`）的精确倒计时。
  - **快捷切换**：展开面板底部支持一键切换 `24H / 12H` 与 `°C / °F`，顶栏支持一键刷新天气、固定展开与打开设置。
- **菜单栏备用入口与双语界面**
  - 保留顶部菜单栏点阵地球图标，点击可随时下拉查看时钟或进入设置，支持右键快捷菜单。
  - 原生支持 **简体中文 / English** 双语界面，默认自动跟随 macOS 系统语言，也支持在设置或右键菜单中实时手动切换（无需重启）。

## 系统要求

- **macOS 26** 及以上版本（Apple Silicon / Intel 通用二进制）

## 安装方式

### 1. 从 GitHub Actions / Releases 下载安装包
1. 下载构建产物 `TimeBar-….dmg` 并双击打开。
2. 将 **Time Bar** 拖拽至 **Applications（应用程序）** 文件夹。
3. 从应用程序中打开 **Time Bar**（首次打开如遇未公证提示，前往 **系统设置 › 隐私与安全性** 点击 **仍要打开** 即可）。

### 2. 本地源码编译安装
```bash
./build.sh            # 编译 build/Time Bar.app
./build.sh --install  # 编译并安装到 /Applications 后自动启动
./build.sh --test     # 运行单元测试
```

每次推送代码至 `main` 分支，GitHub Actions（[release.yml](.github/workflows/release.yml)）会自动运行单元测试、编译通用二进制并打包 `.dmg` 上传至构建 Artifacts（版本号更新时同步创建 Release）。

## 隐私说明

Time Bar 不包含任何账号体系、统计分析或用户追踪，所有城市列表与偏好设置均保存在本地 Mac 上。应用仅在以下场景发起网络请求：

- [Open-Meteo](https://open-meteo.com) 天气预报 API：约每 2 小时获取一次已添加城市的坐标天气；
- Open-Meteo 地理编码 API：在设置中搜索城市时查询城市经纬度与时区；
- 日出与日落时间完全在本地计算。

## 开源致谢与许可

- **上游开源项目**：[mxshell/BetterWorldClock](https://github.com/mxshell/BetterWorldClock)（MIT License，Copyright (c) 2026 Mark Huang）
- **天气数据来源**：[Open-Meteo.com](https://open-meteo.com/)（基于 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) 许可）
- **开源协议**：MIT License，详见 [LICENSE](LICENSE)
