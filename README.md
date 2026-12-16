# Street Fighter 6 服装互换脚本

脚本：[Swap-SF6-Costumes.ps1](Swap-SF6-Costumes.ps1)

这个脚本会读取 `charparam/esf` 下某个角色的两个服装场景文件（`esfXXXvNN.scn.20`），交换它们的**内容**，然后打包成一个可以直接放进 Fluffy Mod Manager（FMM）的 zip。

它只交换场景文件：

- **不修改源目录里的任何文件**；
- **不复制、不修改模型、贴图、材质**；
- **不改 `cmd` 配色文件**，配色会跟随交换后的场景自动变化；
- 不改 `a00`、`a01`、`wts00` 等其它场景。

## 环境要求

- Windows PowerShell 3.0 或更高（已在 Windows PowerShell 5.1 测试）。
- 已经从游戏 pak 中解出角色的场景文件，放在：
  ```text
  C:\Users\GODOPO\Desktop\my\game\mod\SF6\natives\stm\product\charparam\esf\<esfXXX>\
  ```
- 每个角色目录里至少有该角色的两个 `esfXXXvNN.scn.20` 文件。
- **源文件应当是未互换过的原始版本**；如果源目录已经改过，交换结果会叠加。

## 快速开始

在 CMD 或 PowerShell 里执行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\GODOPO\Documents\deepseek-harness\街霸6mod\Swap-SF6-Costumes.ps1"
```

脚本会：

1. 列出可用的角色目录及其服装编号；
2. 提示输入角色（代号或英文名）；
3. 提示输入两个服装编号；
4. 在临时目录里交换两个场景文件的内容；
5. 在当前默认输出目录生成 zip。

默认输出目录是：

```text
C:\Users\GODOPO\Desktop\my\game\mod\SF6
```

## 服装编号

服装编号按 `v` 后面的两位数字加 1 计算，不限于 4 套：

| 游戏内服装 | 场景文件 |
|---|---|
| 服装 1 | `esfXXXv00.scn.20` |
| 服装 2 | `esfXXXv01.scn.20` |
| 服装 3 | `esfXXXv02.scn.20` |
| 服装 4 | `esfXXXv03.scn.20` |
| 服装 5 | `esfXXXv04.scn.20` |

例如 `esf006` 就是桑吉尔夫，`esf004` 是春丽。

## 非交互式用法

直接指定参数：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\GODOPO\Documents\deepseek-harness\街霸6mod\Swap-SF6-Costumes.ps1" -Character esf004 -CostumeA 1 -CostumeB 2
```

交换桑吉尔夫的服装 2 和服装 4（需要源目录里有 `esf006v01.scn.20` 和 `esf006v03.scn.20` 的原始文件）：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\GODOPO\Documents\deepseek-harness\街霸6mod\Swap-SF6-Costumes.ps1" -Character esf006 -CostumeA 2 -CostumeB 4
```

自定义 zip 名：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\GODOPO\Documents\deepseek-harness\街霸6mod\Swap-SF6-Costumes.ps1" -Character esf004 -CostumeA 1 -CostumeB 2 -ModName "swapC1C2forChunLi"
```

## 参数

| 参数 | 默认值 | 说明 |
|---|---|---|
| `-Root` | `C:\Users\GODOPO\Desktop\my\game\mod\SF6\natives\stm\product\charparam\esf` | 角色 `esfXXX` 文件夹所在目录 |
| `-OutputDir` | `C:\Users\GODOPO\Desktop\my\game\mod\SF6` | 输出 zip 的目录 |
| `-Character` | 交互式询问 | 角色代号、角色名或纯数字编号，例如 `esf006`、`Zangief`、`6` |
| `-CostumeA` | 交互式询问 | 第一个服装编号 |
| `-CostumeB` | 交互式询问 | 第二个服装编号 |
| `-ModName` | `swapC{A}C{B}for{角色名}` | 输出 zip 名，也是 zip 里的顶层文件夹名 |
| `-Force` | 关闭 | 覆盖已存在的同名 zip，不询问 |
| `-NoPrompt` | 关闭 | 缺少参数时直接报错，不进入交互询问 |

如果使用其它来源目录，可以这样：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\GODOPO\Documents\deepseek-harness\街霸6mod\Swap-SF6-Costumes.ps1" -Root "D:\SF6_extracted\charparam\esf" -OutputDir "D:\SF6_mods"
```

## 输出格式

默认会生成类似下面的 zip：

```text
swapC2C4forZangief.zip
└─ swapC2C4forZangief/
   └─ natives/
      └─ stm/
         └─ product/
            └─ charparam/
               └─ esf/
                  └─ esf006/
                     ├─ esf006v01.scn.20
                     └─ esf006v03.scn.20
```

zip 里只有交换后的两个场景文件，与现有的 `swapC1C3forZangief.zip` 结构一致：

- 有顶层文件夹；
- 没有 `modinfo.ini`；
- 没有 `cmd` 配色文件；
- 不包含模型、贴图。

脚本会在打包前检查这两个条目是否真的进入了 zip。

zip 里同时写入了完整的目录条目（顶层文件夹以及各级子目录）。FMM 依赖这些目录条目来识别 mod 的根目录；如果 zip 里只有文件条目而没有目录条目，FMM 可能把顶层文件夹当成 mod 路径的一部分，错误地装到游戏目录下的 `swapC2C4forChunLi/natives/...` 这类位置，导致游戏里不生效。

如果你发现 FMM 的 `installed.ini` 或游戏目录里出现了带 `<mod名>/natives/...` 的文件路径，说明装到了错误结构；删除旧 mod 和残留目录后，用当前修正后的脚本重新生成即可。

## 原理

游戏选择某套服装时会加载对应的 `esfXXXvNN.scn.20`。这个场景文件里记录了该套服装引用的模型、材质、贴图、配色和其它资源。

脚本做的是：

```text
mod 里的 v01.scn.20 ← 内容来自原来的 v03.scn.20
mod 里的 v03.scn.20 ← 内容来自原来的 v01.scn.20
```

文件名保持为游戏期望的槽位名，内容来自对方，因此游戏读取服装 2 时会加载服装 4 的整套定义，反之亦然。

## 导入 FMM

把生成的 zip 放进：

```text
C:\Users\GODOPO\Desktop\my\game\Fluffy Mod Manager\Games\SF6\Mods
```

然后在 Fluffy Mod Manager 里启用，启动游戏，先到训练/对战模式测试。

注意如果之前已经启用了同角色的其它互换 mod，先禁用它们，避免多个 mod 覆盖同一批场景文件。

## 源目录已互换的警告

脚本会检查所选场景是否还引用**自己服装编号对应的资源路径**。

例如原本 C1 场景应该引用 `Product/Model/esf/esf006/001`，如果你现在的 `esf006v00.scn.20` 实际引用的是 `003`，脚本会警告：

```text
esf006v00.scn.20 does not reference its own costume folder .../001; it references .../003.
The source may already be swapped, so this run would swap it back.
```

这通常说明源目录里的文件已经是某次交换后的版本。继续执行会把它们换回去。

你当前的 `esf006` 目录只有：

```text
esf006v00.scn.20
esf006v02.scn.20
```

而且它们已经是 C1 与 C3 互换后的内容。因此：

- 不要再直接用脚本交换 `esf006` 的 C1 和 C3，除非你就是想换回原样；
- 要做 `esf006` 的 C2 与 C4，先从游戏 pak 重新解出原始的 `esf006v01.scn.20` 和 `esf006v03.scn.20`，最好把 `v00`、`v02` 也还原成原始版本；
- 脚本不会修改源目录，所以每次运行前确认源目录是不是干净的原始文件。

## 常见问题

**Q：需要交换 `cmd` 配色文件吗？**
不需要。场景文件里包含整套服装的定义，交换场景后配色会自动跟着走。

**Q：需要把模型或贴图文件放进 mod 吗？**
不需要。两套服装的模型和贴图本来就在游戏里，场景文件只负责指向它们。

**Q：为什么提示某个服装编号不存在？**
脚本只认实际存在的 `esfXXXvNN.scn.20`。如果缺少场景文件，先从游戏 pak 解包或换一个可用服装编号。

**Q：为什么我的 C2 或 C4 没有效果？**
确认 mod 里的两个场景文件名正确、路径正确，并确认没有其它同角色 mod 覆盖它们。若源文件本来就缺失，需要先补齐原始场景。

**Q：其它模式里没生效？**
脚本只交换 `vNN` 场景，通常用于训练/对战。其它模式可能使用 `a00`、`a01`、`wts00` 等场景，不在本脚本处理范围内。

**Q：会不会改坏原文件？**
不会。脚本只读取源目录，在 `%TEMP%` 里临时交换内容并打包，结束后清理临时目录；源目录和源文件保持不变。
