# Ghidra 批量反编译 How-To（DesktopHeart / GameAssembly.dll）

适用对象：`<游戏目录>\GameAssembly.dll`（53.5MB，PE x64，Unity 6000.0.67f1，IL2CPP metadata v31.1，image base `0x180000000`）。
本文与 `batch_decompile.ps1`、`make_ghidra_worklist.py`、`DecompileSelected.java` 配套；本轮**没有**启动 Ghidra 冷导入（首次导入 53MB 的 IL2CPP DLL 通常 10–30+ 分钟），所有命令只在 `-Mode plan` 下验证过（5 个类 → 124 个去重函数地址，如 `0x180371cc0 CharacterGazeController.get_Mode`）。

## 0. 本机事实

| 项 | 值 |
|---|---|
| Ghidra | `H:\ghidra\ghidra_12.2_PUBLIC`（`support\analyzeHeadless.bat`） |
| JDK | `H:\ghidra\jdk-21.0.13+9`（Ghidra 12.2 需要 JDK 21，`java` 不在 PATH，必须设 `JAVA_HOME` 或 `JAVA_HOME_OVERRIDE`） |
| 已有 Ghidra 工程 | `H:\ghidra\proj\eaac.gpr`、`grfn.gpr`（与本游戏无关；本轮结束时尚无 Java/Ghidra 进程在跑） |
| REA CLI | `H:\rea-tools\node-v24.22.3-win-x64\node.exe H:\rea-tools\rea\node_modules\rea-agents\scripts\rea.mjs`（rea-agents 6.9.0，`decompile <path> <address> --provider ghidra --format json`） |
| 全量 RVA 地图 | `recon\decompiled\METHOD_INDEX.md` + `METHOD_INDEX_stats.json`（每类每方法 RVA，已由 evidence JSON 生成） |
| 百万行种子 | `H:\F261216R3-rework\ai_emotion\tools\decompile\ghidra_seeds.txt`（109,313 行，`0x180xxxxxxx<TAB>function<TAB>Class$$Method`，地址=0x180000000+RVA） |

## 1. 两阶段：先建工程，再批量

**阶段 A — 冷导入（只做一次，单独跑，预期 10–30+ 分钟，不要用单函数超时去卡它）**

```powershell
$env:JAVA_HOME='H:\ghidra\jdk-21.0.13+9'; $env:PATH="$env:JAVA_HOME\bin;$env:PATH"
H:\ghidra\ghidra_12.2_PUBLIC\support\analyzeHeadless.bat H:\ghidra\proj desktopheart `
  -import "H:\F261216R3\F261216R3\デスクトップハート_～PCに住んでる、お着替えっちな彼女～\デスクトップハート ～PCに住んでる、お着替えっちな彼女～\GameAssembly.dll" `
  -analysisTimeoutPerFile 1800
# 产出 H:\ghidra\proj\desktopheart.gpr + desktopheart.rep；脚本里可用 -CreateProject 自动执行这段
# 也可以在 Ghidra GUI 里 File > Import File，Analysis 完成后保存；对 53MB DLL 建议 -Xmx 设 6–8G（launch.properties MAXMEM=4G 可改或命令行 -max-cpu）
```

**阶段 B — 批量反编译（工程已存在）** 两种引擎任选：

### B1. REA CLI（按函数独立调用，适合增量/抽查）

```powershell
$env:REA_GHIDRA_PROJECT_PATH = 'H:\ghidra\proj\desktopheart.gpr'   # 必须是 .gpr 标记文件
$env:REA_GHIDRA_PROGRAM_NAME = 'GameAssembly.dll'                  # 工程根程序名
$env:REA_GHIDRA_STARTUP_TIMEOUT_MS = '1800000'                     # 冷启动/首次查询上限 30 分钟；REA 默认 330000ms
# REA 的 Ghidra provider 会打开指纹绑定的 owned 副本（-process -noanalysis -readOnly），不改原工程。
# 另见 REA_GHIDRA_CHECKPOINT_DIR（owned ephemeral 工程的断点目录，跨进程复用/清理见 REA 文档）。
powershell -NoProfile -ExecutionPolicy Bypass -File H:\F261216R3-rework\recon\tools\decompile\batch_decompile.ps1 `
  -Mode rea -Classes CharacterTouchController,CharacterReactionController,CharacterExpressionController,CharacterGazeController,AffectionLevelController `
  -OutDir H:\F261216R3-rework\recon\decompiled\ghidra
# 每个函数输出 <Class>__<Method>_<VA>.rea.json；脚本跳已存在文件，可断点续跑
# 单独一条命令形如：
# node.exe rea.mjs decompile "<GameAssembly.dll>" --procedure ram:0x180371cc0 --provider ghidra --format json
# 地址加 ram: 前綴（Ghidra 默认地址空间），不要写成 0x180... 裸地址，REA 会先当文件偏移解析。
```

### B2. Ghidra headless + 自定义脚本（一次 JVM 跑完整列表，更快）

```powershell
$env:JAVA_HOME='H:\ghidra\jdk-21.0.13+9'; $env:PATH="$env:JAVA_HOME\bin;$env:PATH"
powershell -NoProfile -ExecutionPolicy Bypass -File H:\F261216R3-rework\recon\tools\decompile\batch_decompile.ps1 `
  -Mode headless -Classes CharacterTouchController,CharacterReactionController `
  -OutDir H:\F261216R3-rework\recon\decompiled\ghidra
# 等价裸命令：
# analyzeHeadless.bat H:\ghidra\proj desktopheart -process GameAssembly.dll -noanalysis -readOnly `
#   -scriptPath H:\F261216R3-rework\recon\tools\decompile `
#   -postScript DecompileSelected.java <worklist.tsv> <outdir>
# DecompileSelected.java 读 worklist（address<TAB>class<TAB>method），对每个地址 getFunctionAt/getFunctionContaining
# 用 DecompInterface 反编译 180s，每个函数写 <Class>__<Method>_<VA>.c（头部含类/方法/种子地址/函数入口）。
# 已用 -noanalysis 复用工程内已有分析；若工程是新建未分析，去掉 -noanalysis。
```

注意：`analyzeHeadless` 的 `-process ... -postScript A args` 中脚本参数跟在脚本名后即可（Ghidra 会原样传给 `getScriptArgs()`）；`-readOnly` 不会写回工程；需要并发读同一工程时先复制 `desktopheart.rep` 再到副本上执行，避免锁冲突。

## 2. 生成 worklist（从 evidence JSON，不依赖 Ghidra）

```powershell
python H:\F261216R3-rework\recon\tools\decompile\make_ghidra_worklist.py `
  -o H:\F261216R3-rework\recon\tools\decompile\worklist_reaction.tsv `
  --classes CharacterReactionController,ReactionExpressionController,ActivityReactionTable
# 或按正则： --class-regex "^Character(Touch|Reaction|Expression|Gaze|LipSync)"
# 或全量（约 13 万函数，仅规划用）： --all-game --max-functions 2000
# 或只取已有种子中属于所选类的： --seeds H:\F261216R3-rework\ai_emotion\tools\decompile\ghidra_seeds.txt --classes X
```

`batch_decompile.ps1` 的参数内置了这些步骤，首次运行会调用上面的 Python 生成 worklist；默认 `-Mode plan` 只打印命令与估算（暖态约 3–8 秒/函数；124 函数约 10 分钟）。`-DryRun` 该模式不会启动 Node/Ghidra。

## 3. 环境变量与常见坑

| 变量 | 用途 |
|---|---|
| `REA_GHIDRA_PROJECT_PATH` | 指向已存在工程的 `.gpr` 文件；REA 以只读 owned 副本方式复用，需指纹匹配 |
| `REA_GHIDRA_PROGRAM_NAME` | 工程内根程序名（`GameAssembly.dll`） |
| `REA_GHIDRA_STARTUP_TIMEOUT_MS` | 首次/冷 Ghidra 查询上限（ms），默认 330000；给的例子是 1800000 |
| `REA_GHIDRA_CHECKPOINT_DIR` | REA owned ephemeral 工程的断点目录（持久化可编辑状态需在启动 REA 前设置） |
| `JAVA_HOME` / `PATH` | headless 直接调用时需要 JDK 21；`analyzeHeadless.bat` 没有 `java` 在 PATH 时会失败 |
| `_JAVA_OPTIONS=-Xmx8G` 或 `launch.properties` 的 `MAXMEM` | 53.5MB DLL 的 analysis 内存；默认 4G 可能吃紧 |

坑：
- PowerShell 默认执行策略禁止直接运行 `.ps1`：统一用 `powershell -NoProfile -ExecutionPolicy Bypass -File ...`。
- 路径含 `～`、日文、括号：在 PowerShell 里用变量传参（脚本已用参数化 `$GameAssembly`），不要手工拼双引号命令；控制台乱码只是显示，文件路径变量本身是对的（必要时 `chcp 65001`）。
- RVA→VA：`0x180000000 + RVA`（如 `CharacterTouchController.get_IsTrackingTouch` 0x374830 → `0x180374830`）；Ghidra 里传 `ram:0x180374830`。
- 共享方法体（去重后 103,515 个 code RVA vs 130,932 个有代码方法槽）：worklist 生成器按地址去重，首个属主命名；别名可另查 `METHOD_INDEX_classes.csv`。
- `-noanalysis` 只适用于已完成分析的工程；冷工程请先 `-import` 完整分析（或导入时 `-analysisTimeoutPerFile 1800`）。
- 单函数首次调用若报 `provider_timeout` 且提示 `ghidra.startup_timeout_ms`：按 REA 指南把 `REA_GHIDRA_STARTUP_TIMEOUT_MS` 调大后重试一次；不要重复同一未变更的冷调用。
- 不要在本机同时跑多个 Ghidra 批量；JVM 内存与 CPU 会互相拖慢，且工程锁会冲突。

## 4. 覆盖范围建议（按投入产出）

1. **优先**：`CharacterTouchController` / `CharacterReactionController` / `ReactionExpressionController` / `CharacterExpressionController` / `CharacterGazeController` / `AffectionLevelController` / `DesktopCompanionModeController`（触摸→反应→表情闭环，与 `ai_emotion/reconstructed` 互相校验）。
2. `AudioLipSyncController` 选 I/O 入口与 `AudioLipSyncPcmAnalyzer` 纯计算（`AudioLipSyncMath`），避免反编译全部 618 个方法（大量属性访问器/生成方法）。
3. `DesktopCompanionFeatureUIController` 只挑事件处理器（961 方法中大量是 UI 生成器/按钮绑定），先看 `METHOD_INDEX.md` 里的代表 RVA。
4. 其余系统按 `METHOD_INDEX.md` 第 6 节模块顺序排期。

## 5. 产物位置

- 脚本/文档：`H:\F261216R3-rework\recon\tools\decompile\`（`batch_decompile.ps1`、`make_ghidra_worklist.py`、`DecompileSelected.java`、`ghidra_seeds` 引用、`worklist_sample.tsv`）。
- 以后反编译输出建议：`H:\F261216R3-rework\recon\decompiled\ghidra\<Class>\<method>_<VA>.c`。
