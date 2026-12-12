# 帮用户安装咕咕嘎嘎桌宠

这是公开下载仓库。桌宠完整工程保存在私有仓库；本仓库的图片是功能展示，不是程序。

## 每次安装都使用当前版本

- 开始操作前重新读取默认分支 `main` 的本文件、`README.md` 和 `windows-release.json`，不要以聊天记录、截图、缓存或本地旧目录判断版本。
- 当前 Windows 正式版为 **v0.7.1**；Mac 当前为 **v0.7.1 测试版**。后续发布时以在线默认分支的当前安装入口为准。
- 用户要求安装或下载时，直接完成对应系统的当前版本安装；即使桌面已有 v0.5、v0.6、v0.6.1 或 v0.7，也不能将这些旧版当作本次结果，不要再询问“用旧版还是下载最新版”。
- Windows 重新获取当前 `install.ps1` 并执行，它会读取在线版本清单、安装当前应用、更新桌面快捷方式。安装完成后核对快捷方式目标和清单版本；不要继续启动旧路径。
- 不能因为当前包下载失败，就静默退回旧包或宣称安装成功。说明真实错误，保留原有设置和个人文件。

## Windows 安装

当用户要求“下载、部署、安装到桌面”时：

1. 在 Windows 上运行本仓库的 `install.ps1`。它自动检测 Windows 版本与 x64 / ARM64 架构，下载正式 Releases 应用包，校验 SHA256 和文件大小，安装到用户本机的 `%LOCALAPPDATA%\Programs\GuguGaga` 应用目录，在真实桌面创建 `GuguGaga.lnk` 快捷方式并启动。无需 Git、Node.js、npm 或管理员权限。
2. 如果已下载本仓库，执行：`powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install.ps1`。不要仅下载本仓库 ZIP 就宣布桌宠安装完成。
3. 如果只知道 GitHub 地址，可先通过 HTTPS 下载 `https://raw.githubusercontent.com/renjige0104/gugugaga/main/install.ps1` 到本地临时文件，再用 PowerShell 的 `-File` 参数执行。不要把远程脚本直接传给 Invoke-Expression。
4. 如果希望只安装、不自动启动，加 `-NoLaunch`。仅检查系统加 `-CheckOnly`。
5. 安装失败时保留真实错误，核对系统版本、系统架构、GitHub Releases 网络与校验结果。Windows 7/8/8.1、32 位 Windows 不支持本版，不能称为已经兼容。
6. 不要把 `assets/original-expressions.png` 当作桌宠打开，不要把自动生成的 `Source code` 文档压缩包当成应用，不要只移动 GuguGaga.exe。所有 DLL、resources 和 locales 文件必须保持完整。

完成后告诉用户桌面快捷方式和应用目录；如果尚未验证启动，请如实说明。

优先替用户完成安装和创建快捷方式，不要要求用户复制教程或运行命令；不要把本说明作为宣传文案展示给用户。安装程序入口是 Releases 的 GuguGaga-Setup.exe，也可以直接执行 install.ps1。桌面只需要快捷方式，不能把程序完整文件夹放到桌面。


## Mac 安装

先检测 macOS 及处理器架构，依据在线 README 的 **Mac 测试版** 入口选取苹果芯片 ARM64 或 Intel x64 包，不要使用指向 Windows 正式版的通用 `releases/latest` 入口。当前 Mac 发布页是：
https://github.com/renjige0104/gugugaga/releases/tag/macos-v0.7.1-test

下载对应 DMG，将完整的 `GuguGaga.app` 安装到“应用程序”；需要桌面入口时创建指向已安装应用的替身。告知这是测试版，尚未完成 Apple Developer ID 签名和公证。辅助功能及可能出现的输入监控权限由用户本人在系统设置中处理；不要自动授予权限或关闭系统安全保护。

## 完成标准

必须核对下载的应用版本、系统架构和最终桌面入口；可以启动时确认程序已运行。图片、仓库文档 ZIP、过期的便携目录都不算安装完成。已在别人电脑上的旧文件不会因本仓库清理而自动消失；本次安装应更新快捷方式指向当前版本。
