# tools/decompile 说明

本目录保存 DesktopHeart IL2CPP 静态分析的可复现工具与中间产物。只做静态读取，不修改 `H:\F261216R3-verify` 或游戏安装。

## 文件

| 文件 | 用途 |
|---|---|
| `disasm_key_functions.py` | pefile + capstone 线性反汇编选定方法，PE ImageBase `0x180000000`，生成 `decompiled\asm\*.asm` 和 `_index.tsv` |
| `ghidra_seeds.txt` | REA `inspect-il2cpp-metadata --ghidra-seeds` 生成的函数种子，109,313 行，格式 `0x地址<TAB>function<TAB>Type$$Method` |
| `ghidra_metadata_evidence.json` | 上述种子生成时保存的 IL2CPP metadata Evidence（约 48 MB） |
| `rea_seeds.log` / `rea_seeds_status.txt` | 种子生成日志与退出状态（exit=0，30.5 秒） |
| `rea_decompile_emit.log` | Ghidra 单函数尝试日志（本次 0 字节，超时中止） |
| `disasm_run.log` | 反汇编脚本运行日志 |

分析报告位于 `decompiled\key_functions.md`；Ghidra 尝试记录位于 `decompiled\ghidra_attempt.md`；源码重建方案位于 `decompiled\SOURCE_REBUILD_PLAN.md`。

## 1. 重新生成种子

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

关键选项：

- `--binary`：把 metadata 中的方法地址与 PE 的 RVA 对齐；不提供则没有地址种子。
- `--ghidra-seeds`：输出 `0xVA<TAB>function<TAB>Type$$Method` 文本；**Ghidra 不会自动消费该文件**，需要 REA 自身流程或自定义 Ghidra 脚本导入命名。
- `--generic-instances`：需要泛型实例方法种子时再加；会显著增大输出。
- `--seed-base`：默认使用 PE 链接基址；本 DLL 为 `0x180000000`。

本次实测：30.5 秒，exit=0，109,313 行。

## 2. 反汇编关键函数

```powershell
python 'H:\F261216R3-rework\ai_emotion\tools\decompile\disasm_key_functions.py'
```

默认参数：

- binary：`H:\F261216R3-verify\GameAssembly.dll`
- skeleton：`H:\F261216R3-rework\metadata\dump_skeleton.cs`
- out：`H:\F261216R3-rework\ai_emotion\decompiled\asm`

脚本行为：

1. 用 pefile 解析 PE；确认 ImageBase 为 `0x180000000`。
2. 从 `dump_skeleton.cs` 建立 `RVA → Type::Method` 映射（本次 103,515 个不同 RVA）。
3. 对 `TARGETS` 中每个方法：
   - 从入口线性反汇编，遇到第一个 `ret`/`int3` 截止（最大 32 KB）；
   - 对 `ret` 之后的直接跳转目标（提前返回块、异常块）单独反汇编，同样在 `ret`/`int3` 截止，最多 8 个附加块；
   - 直接 `call`/`jmp` 目标若在骨架映射中，注释 `Type::Method`；
   - RIP 相对操作数解析目标 VA/RVA/文件偏移/节名，并尝试读取 8 字节 qword。
4. 写 `decompiled\asm\<名称>.asm` 与 `_index.tsv`。

要增加方法，在 `TARGETS` 中加入 `(文件名词干, RVA, 描述)` 即可；RVA 可从 `metadata\dump_skeleton.cs` 的 `// rva=0x...` 取得，或从 `evidence\F261216R3-il2cpp-evidence.json` 的 `normalized_result.method_addresses` 查询。

局限：

- 只覆盖 `TARGETS` 列表，不是全量反编译；`dump_skeleton.cs` 中没有名字的 `0x1802xxxxx` 调用（IL2CPP 编译器辅助/元数据初始化/写屏障/空引用抛异常等）不会被命名。
- IL2CPP 字符串字面量常放在 metadata usage 槽里，静态反汇编看到的是 `[rip+...]` 指向的 `.data` 槽，qword 可能为 metadata usage 索引而不是最终字符串指针；本脚本只打印原始 qword。
- 线性反汇编只保证主路径与直接跳出的早期返回块；间接跳转（虚调用、委托、switch jump table）需要靠类型/运行时信息。
- 反汇编是静态推断，不能替代运行行为；字段偏移名、枚举整数值、调用语义需要运行或类型布局证据验证。

## 3. REA + Ghidra 单函数反编译

```powershell
$env:GHIDRA_INSTALL_DIR='H:\ghidra\ghidra_12.2_PUBLIC'
$env:JAVA_HOME='H:\ghidra\jdk-25.0.5+8'
$env:PATH="$env:JAVA_HOME\bin;$env:PATH"
$env:REA_GHIDRA_STARTUP_TIMEOUT_MS='900000'
$d='H:\F261216R3-rework\ai_emotion\tools\decompile'
$bin='H:\F261216R3-verify\GameAssembly.dll'
& 'H:\rea-tools\node-v24.22.3-win-x64\node.exe' `
  'H:\rea-tools\rea\node_modules\rea-agents\scripts\rea.mjs' `
  decompile $bin 0x180607460 --provider ghidra --format json --full-output `
  *> "$d\rea_decompile_emit.log"
```

- 地址用 VA（ImageBase + RVA），例如 `Emit` RVA `0x607460` → `0x180607460`。
- `--format json --full-output` 保留完整 Evidence 结构；若只需要伪代码，可先试 `--filter-output` 或普通 toon 输出。
- **首次分析 53 MB `GameAssembly.dll` 非常慢**。本次在 10 分 52 秒主动中止时日志仍为 0 字节，未拿到结果；这不能证明命令有错，只能说明第一次导入/分析没在限时内完成。把 `REA_GHIDRA_STARTUP_TIMEOUT_MS` 调到 30 分钟、放后台/单独终端等待，或先做一次 Ghidra headless 预分析，都能减少重复冷启动成本。
- Ghidra 成功后建议复用已有分析结果，不要每个函数都重新导入。`decompile-all` 可用于批量导出（先小范围验证）：

```powershell
& 'H:\rea-tools\node-v24.22.3-win-x64\node.exe' `
  'H:\rea-tools\rea\node_modules\rea-agents\scripts\rea.mjs' `
  decompile-all $bin --provider ghidra --output "$d\ghidra\out" `
  --address-start 0x180573000 --address-end 0x180579000 `
  --limit 200 --resume --format json --full-output `
  *> "$d\rea_decompile_expression.log"
```

`--output` 目录需预先创建；`--layout address` 默认按地址命名；`--resume` 可续跑且不覆盖已有函数文件。完整批量分析整个 DLL 的耗时和输出体积都很大，应先限定 `--address-start/--address-end`、`--name` 或 `--namespace`。

## 4. Ghidra 12.2 headless 直接路线

```powershell
& "$env:GHIDRA_INSTALL_DIR\support\analyzeHeadless.bat" `
  'H:\F261216R3-rework\ai_emotion\tools\decompile\ghidra_project' `
  DesktopHeart -import 'H:\F261216R3-verify\GameAssembly.dll' `
  -overwrite
```

`-import` 完成后项目会保留分析结果，后续用 `-process` + `-postScript` 调用自定义脚本导出伪代码/交叉引用；也可以再由 REA 的 Ghidra provider 复用。注意：直接 headless 不会自动应用 `ghidra_seeds.txt` 的命名，需要自己写脚本解析该文本并 `createFunction`/`createLabel`，或依赖 REA 内部的种子导入逻辑。
