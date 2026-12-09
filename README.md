# 鲨臂子

在豆包电脑版进入「工作」，选择本地电脑，复制下面整句。

> 豆包你好，请在本地电脑部署 GitHub 上的 SSWWAAme/shark-arms-cursor，识别我是 Windows 还是 Mac，按仓库说明安装对应客户端、应用默认皮肤，并在桌面创建快捷方式。

## 安装入口

先检测本机操作系统，并从本仓库 v1.1.0 获取对应入口文件，再本地运行。安装入口会校验完整包的 SHA-256。下载客户端和创建快捷方式都在当前登录用户的电脑上完成。

| 平台 | 运行入口 | 完整包 |
| --- | --- | --- |
| Windows | 用 Windows PowerShell 运行 [setup-windows.ps1](setup-windows.ps1) | [自动下载并合并完整包](setup-windows.ps1) |
| macOS | 用 /bin/sh 运行 [setup-macos.sh](setup-macos.sh) | [Mac 完整包](https://github.com/SSWWAAme/shark-arms-cursor/releases/download/v1.1.0/shark-arms-cursor-macOS.zip) |

Windows 10/11 x64 和支持 x64 仿真的 Windows 11 ARM64 使用主题客户端。默认应用「鲨臂子」，桌面快捷方式可重新打开客户端。旧系统和 32 位 Windows 使用静态方案及桌面目录入口。如果老系统无法下载或解压，请让豆包下载完整包并解压，再用系统 PowerShell 运行里面的 install-windows.ps1。

macOS 14 及以上自动检测并安装作者发布的 Mousecape SwiftUI，应用默认 .cape 并在桌面创建 Mousecape 入口。首次打开可能需要本人确认系统提示。老版本 macOS 可用已适配的 Mousecape 手动导入。切换主题请从完整包的「主题文件」中选择对应文件；红点可换兼容版。

![鲨臂子十七种动作与热点](preview.png)

Windows 含 17 种角色图，较早系统显示其支持的角色。Mac 包映射 51 个系统标识，部分应用自绘指针。预览里的红色十字仅用于标示热点。

Windows 安装入口会自动逐段校验、合并完整 ZIP 并安装。中断后再次运行会复用已校验的分段。只想取得完整 ZIP 时可以运行 setup-windows.ps1 -DownloadOnly。手动操作无需逐个下载分段。
