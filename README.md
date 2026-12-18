# ai-interact — DesktopHeart AI Takeover & Reconstruction

对《デスクトップハート ～PCに住んでる、お着替えっちな彼女～》(DesktopHeart_(DLsite), Unity 6000.0.67f1, IL2CPP) 的
**AI 接管 Mod + 等价逻辑重建 + 资源/反编译流水线**。

玩家触摸游戏角色 → 触摸事件 → 侧车维护的 10 维情绪状态（触摸部位/手势/强度冲击 + 时间衰减）→
OpenAI Chat Completions 兼容 LLM 决策 → 回写游戏：对话框气泡台词、表情、舞蹈/姿势、H 奖励场景、
成人道具、迷你动作、内容模式、拍照等。带 AI 模式开关（关闭时游戏预设照常工作）。

## 目录结构（本仓库只放源码/文档/脚本；大体积导出与本地密钥不入库）

```
mod/                         BepInEx 6 IL2CPP 插件 + Python 侧车（AI 接管主体）
  plugin/                    C# 插件源码（Plugin.cs / AIEmotionBehaviour.cs / TouchEmitPatch.cs / NativeSuppressionPatches.cs）
  sidecar/                   emotion_server.py（HTTP 127.0.0.1:8765，情绪状态机 + LLM + 动作队列）
                             config.example.json（模板；真实 config.json 含 API Key，已 .gitignore）
  tests/                     侧车单测、mock OpenAI、游戏内 e2e 脚本与报告
  reconstructed/             纯 C# 等价逻辑重建工程（EmotionEngine / TouchRouter / TakeoverPolicy / ChatCompletionsRequest）
  decompiled/                关键函数反汇编分析（key_functions.md + asm/）
  metadata/                  对话/语音/动作/UI 等 API 调研记录
  README.md                  功能、安装、协议、配置、验证详情
recon/                       整工程重建流水线产物索引（大文件保留在 H 盘本地，不入库）
  docs/                      AssetRipper 全量导出报告 / Cpp2IL+Il2CppDumper 反编译报告 / 独立 Host 报告
  decompiled/                METHOD_INDEX.md（全量类型/方法/RVA 索引）
  host/                      “自己的程序调用导出资源”的 .NET 6 主机原型（情绪/对话/表达式/TTS 占位）
  tools/                     Ghidra 批处理脚本与反编译说明、make_method_index.py 等
```

本地大体积产物（不提交）：`H:\F261216R3-rework\recon\export\DesktopHeartRebuild\ExportedProject`（AssetRipper 导出，6.72 GiB / 21,798 文件）、
`recon\engines`（Unity 6000.0.67f1 安装器/安装目录）、`recon\UnityProject\DesktopHeartRebuild`（组装后的 Unity 重建工程）。

## 快速开始（Mod）

1. 游戏目录安装 BepInEx 6 IL2CPP（已验证 `6.0.0-be.793`），首次启动生成 `BepInEx\interop`。
2. 构建插件：`dotnet build mod\plugin\DesktopHeart.AIEmotion.csproj -c Release -p:BepInExDir=<游戏\BepInEx>`，
   把 `DesktopHeart.AIEmotion.dll` 放到 `BepInEx\plugins\`。
3. 复制 `mod\sidecar\emotion_server.py` 与 `config.example.json` → `BepInEx\plugins\DesktopHeart.AIEmotion-sidecar\config.json`，
   填写 `openai.api_base` / `openai.api_key` / `openai.model`；Node 6 以上 Python 即可运行（仅标准库）。
   关思考示例：`"extra_body": {"reasoning_effort": "none"}`。
4. 启动游戏。F9 切换 AiMode（写回 cfg）；F10 紧急复位（ForceNormal/StopDance/StopPose/RequestFinish）。

详细协议/配置/实测记录见 `mod/README.md` 与 `mod/tests/*.md`。

## 重建路线

- 资源：AssetRipper 2.0.0 无头 Web API 全量导出 Unity 6000.0.67f1 工程（Assets/ProjectSettings，1587 个脚本占位）。
- 反编译：Cpp2IL 2022.1.0-pre.21 + Il2CppDumper v6.7.46 产出全量元数据/dump（方法体为桩或 ISIL，见 `recon/docs/DECOMPILE_REPORT.md`）；
  关键函数伪代码见 `mod/decompiled/`；Ghidra 批处理说明在 `recon/tools/ghidra_batch_howto.md`。
- 自己的程序：`recon/host/`（.NET 6 自测通过）+ `mod/reconstructed/` 提供不依赖 Unity 的等价逻辑内核。

## 保密

`**/config.json`、`state_store.json`、`save_backup/`、日志、导出的游戏资源与引擎安装包均不提交；请勿把 API Key 写入受版本控制的文件。
