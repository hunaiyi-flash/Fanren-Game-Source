# 凡人修仙传游戏源码开源

**慕兰赌战 · 逐影 XVI ｜ 16mod ｜ Godot 4.8 ｜ Windows 键鼠**

这是一个非官方、非商用的同人动作游戏试玩工程。你可以自己跑起来玩，拆开看看一口飞剑如何出鞘再归位，或者把遇到的 Bug 修掉，给其他玩家送一个补丁。

[制作手记](docs/MAKING_OF.md) · [反馈问题](https://github.com/2914888783-bit/Fanren-Game-Source/issues) · [参与修复](CONTRIBUTING.md) · [个人非商业使用许可](LICENSE.md)

## 先选一条路

在天一城，云露要和韩立比神识。你可以按 **1** 接下比试，也可以按 **2** 直接斗法。选斗法后以韩立出场，按 **O** 化形李化元，场景转入月下花海。再按一次就能回来。不同形态共用气血和灵力。

两条路线都能接回十人入阵和血罗罩破阵。神识比拼要成功化解三次，斗法要击败云露。败北可按 R 重试，或按 Enter 重选。回到标题会重置本轮进度。试玩范围到血罗罩破阵为止。

## 第一次运行

仓库提供脚本、场景、着色器、模型与音效生成器。**请先生成资源，再用 Godot 打开工程**。原动画、原声、第三方音乐和字体文件不随源码分发。六段过场缺省显示可跳过的文字卡，菜单、远景和部分音效使用本地生成版本。无须自行找视频，运行时不联网。

1. 在本页选择 **Code → Download ZIP** 并解压，或用下面的 Git 命令获取。进入包含 `project.godot` 的目录。
2. 准备 Godot 4.8 标准版、Python 3.12 和本机可用的中文字体。无需 Blender。以下 PowerShell 命令中的 `godot` 代表 Godot 4.8 控制台程序。没有配置 PATH 时，把它换成实际的可执行文件路径。
3. 依次运行以下命令。安装 Python 依赖时可能需要联网，生成和运行游戏都使用本地文件。

```powershell
# 用 ZIP 的玩家跳过这两行
git clone https://github.com/2914888783-bit/Fanren-Game-Source.git
cd Fanren-Game-Source

python -m venv .venv
New-Item -ItemType File -Force .venv/.gdignore
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe tools/build_assets.py
godot --headless --import
godot --path .
```

看到 `OK: 63 assets` 后，生成器已经写好 4 个角色模型、50 个音效和 9 张贴图。第一次导入模型需要一点时间。也可以在生成后用编辑器导入 `project.godot`，按 F5 运行主场景 [passage.tscn](passage.tscn)。

- 如果找不到中文字体，运行 `$env:DUEL_FONT = "C:\Windows\Fonts\msyh.ttc"`，把示例换成本机存在的中文字体路径，再运行生成器。字形影响麻将牌面。
- 若出现缺失 GLB、图片或 WAV 的报错，关闭编辑器，运行 `.\.venv\Scripts\python.exe tools/build_assets.py --check`。缺少文件时重新生成、导入。生成器会覆盖同名生成物，请把手工改动保存在生成脚本里。
- 项目使用 GL Compatibility 渲染，默认窗口 1920 × 1080，UI 基准为 1280 × 720。推荐用 Windows 键鼠体验。其他平台未实机核验。

## 操作速查

按 Enter 从标题入阵，空格、Enter 或左键可以跳过当前过场。神识路线等紫色光圈收进金环时按 F 或左键，每次只按一下。

| 操作 | 韩立 · 天一城 | 李化元 · 月下花海 |
| --- | --- | --- |
| WASD / 空格 / Shift | 平移、升、降 | 同左 |
| 鼠标 / 滚轮 / F | 转动、拉近拉远、临时对准目标 | 同左 |
| 左键 | 点按御剑，长按约 0.22 秒持续出剑并锁定，松开恢复自由视角 | 近身突刺，三剑实际命中后解锁牌阵 |
| Q | 点按剑雨，长按约 0.82 秒聚剑齐射 | 金牌阵护体 |
| 右键 | 辟邪神雷，可接冰封 | 金蛟，合围后抓住破障窗口 |
| R | 乾蓝冰焰 | 金砖合围，消耗牌印 |
| E / C | 雷遁 / 收展风雷翅与飞剑 | 踏风 / 收展环绕牌 |
| O / T | 化形李化元 | 复归韩立 / 满剑意时万剑归一 |

**血罗罩内有独立键位。** 只能操控韩立，Shift 疾飞，C、Ctrl 或 X 下降。击败血尸并等试宝演出结束，按住 V 看裂纹，F 对准。靠近至 8 米内按 G，松开方向键再按 E 穿出缺口。错过窗口可重新破罩。

Esc 或 Tab 暂停，暂停后按 Backspace 回标题。M 静音，F11 切换全屏。

## 修改和验证

在完成资源生成和导入的工程目录运行。只修改脚本时可先跑相关测试。

```powershell
.\.venv\Scripts\python.exe tools/check.py --godot godot leftlock17 link sky15
.\.venv\Scripts\python.exe tools/check.py --godot godot
```

`--godot` 也可传控制台程序的完整路径。检查脚本逐个运行 [tests](tests) 下的 20 个场景或逻辑测试，遇到非零退出码、超时或日志里的 `ERROR:` 会报失败。无窗口测试覆盖控制、流程、技能、骨骼和材质数据，画面观感和设备帧率还需实机复查。

导出本机 Windows x64 程序需要同版本的 Windows 导出模板。可在编辑器安装匹配的模板，或在 Windows 预设中指定已有的 Release 模板。请不要提交个人模板路径。

```powershell
New-Item -ItemType Directory -Force build
godot --headless --export-release Windows build/CloudDuel.exe
```

## 源码从哪里看

| 想改什么 | 先看这里 |
| --- | --- |
| 路线选择、通关条件、输入 | [front.gd](scripts/front.gd) 和 [trial.gd](scripts/trial.gd) |
| 技能消耗、冷却、冰焰和破罩 | [battle.gd](scripts/battle.gd) |
| 化形、架剑、反击和麻将合围 | [duet.gd](scripts/duet.gd) 和 [mandate.gd](scripts/mandate.gd) |
| 雷遁镜头、飞剑回收 | [sky_lens.gd](scripts/sky_lens.gd) 和 [sky_blades.gd](scripts/sky_blades.gd) |
| 角色网格、衣料、牌面和声音 | [资源生成入口](tools/build_assets.py) 和 [着色器](art) |

## 使用范围

项目以个人非商用游玩、学习和修 Bug 为目的。欢迎 Fork 和免费分享修复补丁。原创代码采用[自定义的个人非商业使用许可](LICENSE.md)，不授予商用权。原作及第三方内容的权利归各自权利人。Godot 与其组件的声明见 [GODOT-LICENSE.txt](GODOT-LICENSE.txt)。
