# SF6 服装互换脚本

## 用法

交互式：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\Swap-SF6-Costumes.ps1"
```

非交互式：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\Swap-SF6-Costumes.ps1" -Character esf004 -CostumeA 1 -CostumeB 2
```

自定义输出名：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\Swap-SF6-Costumes.ps1" -Character esf004 -CostumeA 1 -CostumeB 2 -ModName "swapC1C2forChunLi"
```

指定源目录和输出目录：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\Swap-SF6-Costumes.ps1" -Root "D:\SF6\charparam\esf" -OutputDir "D:\SF6\mods"
```

## 参数

| 参数 | 默认值 | 说明 |
|---|---|---|
| `-Root` | `C:\Users\GODOPO\Desktop\my\game\mod\SF6\natives\stm\product\charparam\esf` | 角色 `esfXXX` 文件夹所在目录 |
| `-OutputDir` | `C:\Users\GODOPO\Desktop\my\game\mod\SF6` | 输出 zip 的目录 |
| `-Character` | 交互式输入 | 角色代号或角色名，例如 `esf006`、`Zangief` |
| `-CostumeA` | 交互式输入 | 第一个服装编号（1 = `v00`，2 = `v01`，3 = `v02`，以此类推） |
| `-CostumeB` | 交互式输入 | 第二个服装编号 |
| `-ModName` | `swapC{A}C{B}for{角色名}` | 输出 zip 名，也是 zip 内的顶层文件夹名 |
| `-Force` | 关闭 | 覆盖已存在的同名 zip |
| `-NoPrompt` | 关闭 | 缺少参数时直接报错，不进入交互输入 |
