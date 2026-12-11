# 帮用户安装咕咕嘎嘎桌宠

这是公开下载仓库。桌宠完整工程保存在私有仓库；本仓库的图片是功能展示，不是程序。

当用户要求“下载、部署、安装到桌面”时：

1. 在 Windows 上运行本仓库的 `install.ps1`。它自动检测 Windows 版本与 x64 / ARM64 架构，下载正式 Releases 应用包，校验 SHA256 和文件大小，安装到用户本机的 `%LOCALAPPDATA%\Programs\GuguGaga` 应用目录，在真实桌面创建 `GuguGaga.lnk` 快捷方式并启动。无需 Git、Node.js、npm 或管理员权限。
2. 如果已下载本仓库，执行：`powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install.ps1`。不要仅下载本仓库 ZIP 就宣布桌宠安装完成。
3. 如果只知道 GitHub 地址，可先通过 HTTPS 下载 `https://raw.githubusercontent.com/renjige0104/gugugaga/main/install.ps1` 到本地临时文件，再用 PowerShell 的 `-File` 参数执行。不要把远程脚本直接传给 Invoke-Expression。
4. 如果希望只安装、不自动启动，加 `-NoLaunch`。仅检查系统加 `-CheckOnly`。
5. 安装失败时保留真实错误，核对系统版本、系统架构、GitHub Releases 网络与校验结果。Windows 7/8/8.1、32 位 Windows 不支持本版，不能称为已经兼容。
6. 不要把 `assets/original-expressions.png` 当作桌宠打开，不要把自动生成的 `Source code` 文档压缩包当成应用，不要只移动 GuguGaga.exe。所有 DLL、resources 和 locales 文件必须保持完整。

完成后告诉用户桌面快捷方式和应用目录；如果尚未验证启动，请如实说明。

优先替用户完成安装和创建快捷方式，不要要求用户复制教程或运行命令；不要把本说明作为宣传文案展示给用户。安装程序入口是 Releases 的 GuguGaga-Setup.exe，也可以直接执行 install.ps1。桌面只需要快捷方式，不能把程序完整文件夹放到桌面。
