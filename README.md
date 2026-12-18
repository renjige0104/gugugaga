<div align="center">

<img src="assets/banner.svg" alt="咕咕嘎嘎 · 陪你敲键盘，也陪你偷偷打个盹" width="100%">

**Windows 正式版 · macOS 测试版 · 透明置顶 · 表情互动 · 便携运行**

[一键安装到桌面](https://github.com/renjige0104/gugugaga/releases/latest/download/GuguGaga-Setup.exe) · [手动下载便携版](https://github.com/renjige0104/gugugaga/releases/latest) · [功能一览](#会做什么) · [上手指南](#怎么陪他玩) · [版本亮点](#v083-更新)

</div>

> 一只坐在键盘前陪你上班的小家伙。你认真打字，他跟着敲；你伸手摸摸，他就笑；不理他一会儿，他会安静睡着。

> **快来下载一个属于你的工作搭子。**

## 一键安装到桌面

下载 [GuguGaga-Setup.exe](https://github.com/renjige0104/gugugaga/releases/latest/download/GuguGaga-Setup.exe) 后双击，自动识别系统并安装桌宠，桌面只创建 **GuguGaga 快捷方式**。以后双击快捷方式就能打开，不用再次下载。程序文件放在本机应用目录，不占用桌面。首次安装需要能连接 GitHub，无需管理员权限。

当前 Windows 正式版：**v0.8.3**。安装入口会获取当前版本，请先从托盘退出旧版，重新下载本页提供的安装器。旧安装器无法识别新版文件。

### 系统要求与手动下载

| 系统 | 对应版本 |
| :--- | :--- |
| Windows 10 / 11，Intel 或 AMD 64 位 | Windows x64 便携包 |
| Windows 10 / 11，ARM64（如部分骁龙设备） | Windows ARM64 便携包 |
| Windows 7 / 8 / 8.1，或 32 位 Windows | 当前版本不支持；安装器会明确提示 |

手动安装请从 [Releases](https://github.com/renjige0104/gugugaga/releases/latest) 选择对应架构的 **Windows 应用 ZIP**，完整解压后运行 **GuguGaga.exe**，保留所有文件。**Code → Download ZIP** 下载的是本站说明、图片和安装入口；不要把表情图片当作程序。

## Mac 测试版

需要 macOS 13 或更高版本。

已提供 **苹果芯片（M 系列）** 和 **Intel** 两种版本：[打开 Mac 测试版下载页](https://github.com/renjige0104/gugugaga/releases/tag/macos-v0.8.3-test)。

| Mac 类型 | 安装包 |
| :--- | :--- |
| 苹果芯片（M 系列） | [下载 ARM64 DMG](https://github.com/renjige0104/gugugaga/releases/download/macos-v0.8.3-test/GuguGaga-macOS-0.8.3-arm64-test.dmg) |
| Intel 处理器 | [下载 Intel DMG](https://github.com/renjige0104/gugugaga/releases/download/macos-v0.8.3-test/GuguGaga-macOS-0.8.3-x64-test.dmg) |

打开 DMG 后，把 **GuguGaga.app** 拖到“应用程序”。打字互动需要你手动允许辅助功能权限；系统另行提示输入监控时也需要手动允许，随后重新打开桌宠。

两种版本均已通过 macOS 15 云端启动与画面渲染检查，尚未完成用户桌面互动实测。**测试包未做 Apple Developer ID 签名和公证，首次打开可能被 macOS 拦截。**

## 四种陪伴状态

<img src="assets/states.png" alt="圆眼镜上班、抱鲸鲨摸鱼、抱枕下班、盖被子睡觉" width="100%">

双击脑袋或道具打开衣柜，双击衣服直接换下一套。可以固定穿圣诞红绒、上班领结、海岛墨镜、星星睡衣或经典白 T，也可以选「随状态换装」。

| 状态 | 选择「随状态换装」时 |
| --- | --- |
| 上班 | 戴圆眼镜、系领结，跟着你敲键盘。 |
| 摸鱼 | 把墨镜架在头顶，闭眼微笑，抱着鲸鲨晃一晃。 |
| 下班 | 换上睡衣，抱着月亮枕休息。 |
| 睡觉 | 戴着睡帽，盖好被子。双击被子切换状态，恢复原来的穿搭。 |

只有上班状态响应打字。衣柜里的「每天自动上下班」默认关闭，开启后按本机时间每天切换，支持跨午夜。手动选择状态会关闭自动切换。

## 会做什么

| 互动 | 小家伙的反应 |
| :--- | :--- |
| 🎭 **状态与表情切换** | 清醒、睡觉、眨眼、皱眉、发呆、微笑、大笑；右击脑袋轮换表情。 |
| ⌨️ **同步陪你打字** | 左右手响应敲击，键帽高亮，胸前弹出字母小键帽。 |
| 🔥 **连续敲键小脾气** | 连续超过 30 次按键会生气；停敲约 3 秒后缓过来。 |
| 💗 **摸头反馈** | 鼠标在头顶轻轻移动会微笑，连续抚摸会大笑并冒爱心。 |
| 💤 **安静睡着** | 上班、下班状态下约 10 秒无互动会打盹；移到人物身上或继续打字会醒来。 |
| 🎵 **机械键盘音效** | 按下与抬起都有声音，支持音效开关和音量调整。 |
| 📌 **保持置顶** | 在右键菜单开关“保持置顶”；置顶选择会记住，下次启动继续使用。 |
| 🖱️ **自由摆放** | 直接拖动人物或键盘；透明空白可点击穿透，减少遮挡。 |
| ⚙️ **随手调整** | 右击键盘或托盘打开设置，支持 75%～150% 大小、暂停、隐藏和退出。 |

## 表情小剧场

<img src="assets/original-expressions.png" alt="正常、眨眼、皱眉、发呆、睡觉、醒来、微笑、大笑八种表情" width="100%">

## 怎么陪他玩

1. 下载并双击 **GuguGaga-Setup.exe**，自动安装并创建桌面快捷方式。
2. 双击桌面 **GuguGaga** 快捷方式，把小家伙拖到喜欢的位置。
3. 开始打字，或把鼠标移到他头上试试。

| 你想做的事 | 操作 |
| :--- | :--- |
| 换个表情 | 右击脑袋（睡觉状态除外） |
| 挪个位置 | 按住人物或键盘拖动 |
| 调大小、声音和字母弹出 | 右击键盘或系统托盘 |
| 让他休息 | 在衣柜里选择「睡觉」 |
| 暂停或退出 | 在右键菜单中选择 |

## v0.8.3 更新

- 新增衣柜、圣诞装扮和四种陪伴状态。
- 优化拖动和双击判定，减少误移动。
- 提前准备键盘音效，优化首次打字的响应和窗口缩放。
- 互动设计参考 [GogaPet](https://github.com/zhx-ic/goga-pet)，桌宠使用原有的 [KuroCat](https://github.com/qianyiai/KuroCat) 2D 引擎。
<details>
<summary><b>使用小贴士</b></summary>

- 请完整保留便携包文件夹，不要只移动 EXE。
- 中文输入时弹出的是拼音按键，不会读取输入框中的已提交文字。
- 按住键不放的系统重复，不会不断增加连击数。
- 输入敏感内容前，可从右键菜单暂停键鼠互动。

</details>

---

<div align="center">

**一点小表情，一天好心情。**

官方下载与使用指南 · Windows v0.8.3

</div>
