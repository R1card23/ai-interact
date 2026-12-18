# Ghidra / REA 尝试记录

## 结论

- **metadata 种子生成：成功**。
- **单函数 Ghidra 反编译（`Emit`）：未完成**。在人工限制的约 10 分钟窗口内没有任何结果输出，随后主动中止；没有保存到 `decompiled\ghidra_emit.txt`。
- 本次未取得 Ghidra 伪代码，`decompiled\key_functions.md` 中的结论全部来自 pefile+capstone 线性反汇编，不依赖 Ghidra 结果。

## 环境

```text
GHIDRA_INSTALL_DIR = H:\ghidra\ghidra_12.2_PUBLIC
JAVA_HOME          = H:\ghidra\jdk-25.0.5+8
PATH               = %JAVA_HOME%\bin;%PATH%
node               = H:\rea-tools\node-v24.22.3-win-x64\node.exe
rea.mjs            = H:\rea-tools\rea\node_modules\rea-agents\scripts\rea.mjs
```

## 1) 种子生成（成功）

命令：

```powershell
$env:GHIDRA_INSTALL_DIR='H:\ghidra\ghidra_12.2_PUBLIC'
$env:JAVA_HOME='H:\ghidra\jdk-25.0.5+8'
$env:PATH="$env:JAVA_HOME\bin;$env:PATH"
$d='H:\F261216R3-rework\ai_emotion\tools\decompile'
$meta='H:\F261216R3-verify\DesktopHeart_(DLsite)_Data\il2cpp_data\Metadata\global-metadata.dat'
$bin='H:\F261216R3-verify\GameAssembly.dll'
& 'H:\rea-tools\node-v24.22.3-win-x64\node.exe' `
  'H:\rea-tools\rea\node_modules\rea-agents\scripts\rea.mjs' `
  inspect-il2cpp-metadata $meta --binary $bin `
  --ghidra-seeds "$d\ghidra_seeds.txt" `
  --detail summary --evidence_output "$d\ghidra_metadata_evidence.json" `
  *> "$d\rea_seeds.log"
```

实际结果（`rea_seeds_status.txt`）：

```text
exit=0 elapsed=30.5176595s
```

产物：

- `tools\decompile\ghidra_seeds.txt`：9,721,153 字节，109,313 行，格式形如 `0x1803181d0<TAB>function<TAB>CameraMover$$Update`。
- `tools\decompile\ghidra_metadata_evidence.json`：48,254,549 字节，`inspect-il2cpp-metadata` 的摘要 Evidence 输出。
- `tools\decompile\rea_seeds.log`：16,214 字节。

说明：`--ghidra-seeds` 生成的是“地址 → `Type$$Method`”的函数种子/命名表；Ghidra headless 不会自动读取这个文件，需要自定义脚本导入或使用 REA 自身的 Ghidra 集成流程。

## 2) 单函数 Ghidra 反编译（超时中止）

命令：

```powershell
$env:GHIDRA_INSTALL_DIR='H:\ghidra\ghidra_12.2_PUBLIC'
$env:JAVA_HOME='H:\ghidra\jdk-25.0.5+8'
$env:PATH="$env:JAVA_HOME\bin;$env:PATH"
$env:REA_GHIDRA_STARTUP_TIMEOUT_MS='900000'
$d='H:\F261216R3-rework\ai_emotion\tools\decompile'
$bin='H:\F261216R3-verify\GameAssembly.dll'
$sw=[System.Diagnostics.Stopwatch]::StartNew()
& 'H:\rea-tools\node-v24.22.3-win-x64\node.exe' `
  'H:\rea-tools\rea\node_modules\rea-agents\scripts\rea.mjs' `
  decompile $bin 0x180607460 --provider ghidra --format json --full-output `
  *> "$d\rea_decompile_emit.log"
$code=$LASTEXITCODE
"exit=$code elapsed=$($sw.Elapsed.TotalSeconds)s" | Tee-Object -FilePath "$d\rea_decompile_status.txt"
```

时间线：

- 启动：约 2026-12-17 22:47:06（`rea_decompile_emit.log` 的创建时间）
- 主动中止：约 22:57:58
- 实际等待：约 10 分 52 秒（略超过任务的“约 10 分钟”上限）

实际结果：

- `tools\decompile\rea_decompile_emit.log`：**0 字节**，没有任何 JSON、伪代码或错误文本。
- `tools\decompile\rea_decompile_status.txt`：**未生成**（说明子进程没有在停止前正常退出并执行到状态写入行）。
- 中止后检查 `node`/`java` 命令行，未发现仍匹配 `rea.mjs`/`ghidra`/`Ghidra` 的残留进程。
- 没有 `decompiled\ghidra_emit.txt`。

性质判断：这是**外部限时导致的未完成**，不是 REA/Ghidra 返回了错误，也没有拿到可确认的启动失败信息。53 MB 的 `GameAssembly.dll` 首次 Ghidra 导入/分析很可能仍需更长时间；`REA_GHIDRA_STARTUP_TIMEOUT_MS=900000`（15 分钟）虽已设置，但本次未等到 REA 自身超时。

## 3) 下一步可复现命令

延长等待并在后台运行（不要在 10 分钟内杀死）：

```powershell
$env:GHIDRA_INSTALL_DIR='H:\ghidra\ghidra_12.2_PUBLIC'
$env:JAVA_HOME='H:\ghidra\jdk-25.0.5+8'
$env:PATH="$env:JAVA_HOME\bin;$env:PATH"
$env:REA_GHIDRA_STARTUP_TIMEOUT_MS='1800000'
$d='H:\F261216R3-rework\ai_emotion\tools\decompile'
$bin='H:\F261216R3-verify\GameAssembly.dll'
& 'H:\rea-tools\node-v24.22.3-win-x64\node.exe' `
  'H:\rea-tools\rea\node_modules\rea-agents\scripts\rea.mjs' `
  decompile $bin 0x180607460 --provider ghidra --format json --full-output `
  *> "$d\rea_decompile_emit.log"
```

首次导入/分析成功后，建议一次跑批量范围（先小范围验证流程）：

```powershell
& 'H:\rea-tools\node-v24.22.3-win-x64\node.exe' `
  'H:\rea-tools\rea\node_modules\rea-agents\scripts\rea.mjs' `
  decompile-all $bin --provider ghidra --output "$d\ghidra\out" `
  --address-start 0x180573000 --address-end 0x180579000 `
  --limit 200 --resume --format json --full-output `
  *> "$d\rea_decompile_expression.log"
```

（`decompile-all` 的 `--output` 目录需预先存在；`--layout address` 默认按地址命名。大范围批量导出要注意磁盘与时间；先确认 `--limit` 小范围结果格式，再扩大。）

如果 REA 持续无输出，可直接用 Ghidra 12.2 headless 预分析，再对目标函数跑脚本：

```powershell
& "$env:GHIDRA_INSTALL_DIR\support\analyzeHeadless.bat" `
  'H:\F261216R3-rework\ai_emotion\tools\decompile\ghidra_project' `
  DesktopHeart -import 'H:\F261216R3-verify\GameAssembly.dll' `
  -overwrite
```

导入完成后再用 `-process`/`-postScript` 调用自定义 Decompiler 脚本，或仍交由 REA 读取已生成的分析结果。Ghidra 首次分析 53 MB IL2CPP DLL 的耗时/内存占用需要按实际机器调整。
