# DesktopHeart AssetRipper 导出报告

- 状态：**成功**（Unity 工程格式导出完成）
- 执行者：agent-8（asset-ripper）
- 原游戏输入（只读，未修改）：`H:\F261216R3\F261216R3\デスクトップハート_～PCに住んでる、お着替えっちな彼女～\デスクトップハート ～PCに住んでる、お着替えっちな彼女～`
- 导出根目录：`H:\F261216R3-rework\recon\export\DesktopHeartRebuild`
- Unity 工程根：`H:\F261216R3-rework\recon\export\DesktopHeartRebuild\ExportedProject`（用 Unity Hub 打开这一层）
- 工具目录：`H:\F261216R3-rework\recon\tools\AssetRipper_2.0.0`
- 统计明细：`H:\F261216R3-rework\recon\tools\export_stats.json`

## 1. 工具与调用方式

- 版本：**AssetRipper 2.0.0**（`AssetRipper.GUI.Free.exe --version` 输出 `AssetRipper.GUI.Web 2.0.0+1ac666f47d8e9dedf96afb0b914c70d7656151ea`；包内 `compile_time.txt` 为 `Mon Aug 24 18:48:30 UTC 2026`）。
- 获取包：`AssetRipper_win_x64.zip`，44,439,367 字节，下载地址 `https://github.com/AssetRipper/AssetRipper/releases/download/2.0.0/AssetRipper_win_x64.zip`（直接下载极慢，改用本机代理 `127.0.0.1:7897` 后完成；ZIP 保留在 `recon\tools\`）。
- 关于 CLI：**2.0.0 官方发布包只有 `AssetRipper.GUI.Free.exe`，没有独立 CLI exe**。它内置 Kestrel 本地 Web 服务，并暴露 `openapi.json`；本次用无头 Web API 等价实现命令行自动化：
  - 启动：`AssetRipper.GUI.Free.exe --headless --port 56123 --log --log-path H:\F261216R3-rework\recon\tools\AssetRipper_2.0.0\run.log`
  - 注意：`--headless`/`--log` 是可选布尔开关，**不要**再传字面量 `true`，否则报 `Too many arguments were supplied.`。
  - 加载：`curl.exe --noproxy '*' -X POST --data-urlencode "path=<原游戏目录>" http://127.0.0.1:56123/LoadFolder` → `302 /`。日志确认 `Unity version: 6000.0.67f1`、`IL2CPP Metadata version 31.1`、`Processed 144127 OK`，与已掌握的原游戏元数据一致。
  - 导出：`curl.exe --noproxy '*' -X POST --data-urlencode "path=H:\F261216R3-rework\recon\export\DesktopHeartRebuild" http://127.0.0.1:56123/Export/UnityProject` → `302 /`，响应头时间 `Fri, 18 Dec 2026 02:36:36 GMT`（北京时间 10:36:36）。无响应体、无 curl 报错。
  - 其他观测接口：`GET /openapi.json`、`/Commands`、`/Export/PrimaryContent`、`/ConfigurationFiles`。`/FailedFiles/View` 在导出后返回 404。
- 导出设置（AssetRipper 2.0.0 Free 默认值，未改）：`ScriptContentLevel=Level2`、`ScriptExportMode=Hybrid`、`ScriptLanguageVersion=AutoSafe`、`ShaderExportMode=Dummy`、`SpriteExportMode=Yaml`、`AudioExportFormat=Default`、`ImageExportFormat=Png`、`TextExportMode=Parse`、`BundledAssetsExportMode=DirectExport`、`EnablePrefabOutlining=false`。
- 耗时：加载约 75 秒；导出进度 `9525/9525`，从开始导出到 `Finished post-export` 约 **7 分 30 秒**；日志结尾为 `Export : Finished exporting assets` → `Copying streaming assets...` → `Saving game assemblies...` → `Finished post-export`。

## 2. 输出工程结构

```text
H:\F261216R3-rework\recon\export\DesktopHeartRebuild\
├─ ExportedProject\                 21,718 文件，6.71 GiB
│  ├─ Assets\                       全部 Unity 资产与脚本
│  ├─ Packages\manifest.json        仅 Unity 内置 modules 依赖（32 项，无第三方包）
│  └─ ProjectSettings\              18 个文件
│     ├─ ProjectVersion.txt         m_EditorVersion: 6000.0.67f1
│     └─ AudioManager.asset, EditorBuildSettings.asset, GraphicsSettings.asset,
│        InputManager.asset, ProjectSettings.asset, QualitySettings.asset,
│        TagManager.asset, TimeManager.asset, ... 等 17 个 .asset
└─ AuxiliaryFiles\                  80 文件，约 13.0 MiB
   ├─ GameAssemblies\               79 个游戏/依赖 DLL
   └─ path_id_map.json              1,327,733 字节（资产 ID 映射，便于回查）
```

- **Unity 工程判定：是**。具备 `Assets/`、`Packages/manifest.json`、`ProjectSettings/ProjectVersion.txt` 与完整基础 ProjectSettings；目标编辑器版本 **6000.0.67f1**（与原游戏一致）。
- 总规模：**21,798 文件 / 7,214,882,918 字节 ≈ 6.72 GiB**（十进制 7.21 GB）；其中 `ExportedProject` 7,201,281,009 字节，`AuxiliaryFiles` 13,601,909 字节；零字节文件 0 个。
- 说明：`Packages/manifest.json` 只列 `com.unity.modules.*` 内置模块，未声明 UGUI/TMP/Input System 等额外包；若打开时出现包/编译问题，先按脚本引用补包。

## 3. 导出规模与资产统计

### 3.1 扩展名 Top（全导出根，含 `.meta`）

| 扩展名 | 文件数 | 大小 |
|---|---:|---:|
| `.meta` | 10,580 | 12.1 MiB |
| `.png` | 3,352 | 3,251.3 MiB |
| `.ogg` | 1,915 | 123.5 MiB |
| `.mat` | 1,689 | 37.0 MiB |
| `.cs` | 1,587 | 3.5 MiB |
| `.asset` | 1,361 | 1,417.7 MiB |
| `.anim` | 678 | 1,734.0 MiB |
| `.txt` | 291 | 8.5 MiB |
| `.shader` | 117 | 1.0 MiB |
| `.dll` | 105 | 16.4 MiB（`Assets/Plugins` 26 + `AuxiliaryFiles/GameAssemblies` 79） |
| `.prefab` | 96 | 17.5 MiB |
| `.controller` | 10 | 0.5 MiB |
| `.ttf` / `.otf` | 7 / 1 | 26.0 / 2.7 MiB |
| `.json` | 5 | 1.3 MiB |
| `.unity` | 2 | 227.5 MiB |
| `.shadervariants` | 1 | 1,736 B |
| `.ico` | 1 | 150,004 B |

### 3.2 关键资产类型（按扩展名/目录去重后）

| 类型 | 数量 | 说明 |
|---|---:|---|
| 场景 Scene（`.unity`） | **2** | `Assets\_MainGame\Scenes\DesktopCompanionMvp.unity` = 238,557,507 B（227.5 MiB，主场景）；`Loading.unity` = 6,517 B。均为 `%YAML 1.1` 的 Unity 场景 YAML。 |
| 预制体 Prefab（`.prefab`） | **96** | 主要位于 `Assets\GameObject\`（如 `Milltina_Tintin_Game`、`BukkakeCursor_NoMissingScripts`）与 `Assets\Resources\evoui\`（Evo*Panel 系列，最大 `EvoSettingsPanel.prefab` 1.87 MB）。 |
| 动画控制器 AnimatorController（`.controller`） | **10** | 含 `MiltinaDesktopIdle.controller`、`nekomimianimation.controller`、`NWhip.controller`、`winganimation.controller`、`tintin_gimic_FX.controller`、`FixedVibeDevice.controller`、`マカロン.controller` 等。 |
| 动画片段 AnimationClip（`.anim`） | **678** | 合计约 1.69 GiB；目录 `Assets\AnimationClip` 含 1,356 个条目（含 `.meta`）。 |
| 材质 Material（`.mat`） | **1,689** | 合计 37.0 MiB。 |
| 贴图 Texture2D（`.png`） | **3,352** | 合计 3.18 GiB；`Assets\Texture2D` 目录 6,538 个条目（含 meta 等）。PNG 是最大体积来源。 |
| 音频 AudioClip（`.ogg`） | **1,915** | 合计 123.5 MiB；`Assets\AudioClip` 目录 724 个条目（含 meta）。无独立 `.wav` 文件。 |
| 网格 Mesh | **约 614 个 `.asset`** | `Assets\Mesh` 共 1,228 个条目（.asset + .meta），约 1.22 GiB；Unity 工程模式下以 YAML Mesh 资产存在，**没有独立 `.fbx`/`.glb`/`.obj` 模型文件**。 |
| ScriptableObject 风格资产（`.asset` 含 `m_Script`+`MonoBehaviour`） | **349** | 327 个在 `Assets\MonoBehaviour\`，22 个在 `Assets\Resources\...`（avatarmode、skinappearance、touch、whip 等子目录）。 |
| 全部 `.asset` | **1,361** | 1,417.7 MiB；除上述 349 个脚本引用资产外，其余约 1,012 个为原生序列化资产（Mesh、Avatar、Cubemap 等）。判定为对前 64 KB 的启发式统计。 |
| 脚本 `.cs` | **1,587** | 全部在 `Assets\Scripts\Assembly-CSharp\`，3.5 MiB；见 §4。 |
| Shader（`.shader`） | **117** | 约 1.0 MiB；`Assets\Shader` 目录 94 个条目（含 meta），其余位于其他目录。 |
| Sprite（YAML） | 208 个条目（104 `.asset` + meta） | 位于 `Assets\Sprite`，采用 YAML sprite 模式，引用 Texture2D。 |
| TextAsset | 20 个条目（10 `.asset`/文本 + meta） | 位于 `Assets\TextAsset`；另有 291 个 `.txt` 分布于 StreamingAssets/Resources 等。 |
| 字体 | `.ttf` 7 + `.otf` 1 | `Assets\Font` 16 个条目。 |

### 3.3 `Assets` 一级目录体积（含 `.meta`，文件数为该目录条目数）

| 目录 | 文件数 | 大小 |
|---|---:|---:|
| `Texture2D` | 6,538 | 3,213.1 MiB |
| `Resources` | 4,642 | 104.4 MiB |
| `Material` | 3,338 | 37.1 MiB |
| `Scripts` | 2,636 | 3.7 MiB |
| `AnimationClip` | 1,356 | 1,734.2 MiB |
| `Mesh` | 1,228 | 1,253.9 MiB |
| `AudioClip` | 724 | 73.3 MiB |
| `MonoBehaviour` | 654 | 152.5 MiB |
| `Sprite` | 208 | 0.5 MiB |
| `GameObject` | 122 | 5.2 MiB |
| `Shader` | 94 | 1.0 MiB |
| `Plugins` | 52 | 4.7 MiB |
| `Cubemap` | 38 | 26.2 MiB |
| `TextAsset` | 20 | 0.3 MiB |
| `AnimatorController` | 20 | 0.5 MiB |
| `Font` | 16 | 28.7 MiB |
| `Avatar` | 6 | 0.7 MiB |
| `_MainGame` | 4 | 227.5 MiB |
| `ShaderVariantCollection` | 2 | <0.1 MiB |
| `StreamingAssets` | 1 | 0.1 MiB |

## 4. 脚本 / 代码还原质量（重要限制）

- 导出脚本：**1,587 个 `.cs`，3.5 MiB**；全部位于 `Assets\Scripts\Assembly-CSharp\`，为 **IL2CPP 导出骨架**。递归目录分布抽查：`DesktopCompanionMvp` 1,132、`RootMotion` 201、`ES3Types` 184、`ES3Internal` 28、`Kirurobo` 6、`UnityTemplateProjects` 1、`Properties` 1，根目录 34。
- **不是完整逻辑反编译**：类型、命名空间、字段、常量、属性、方法签名和形参保留，但方法体是占位实现（`return default/false/0/null;`、空 `void` 等）。抽查 `DesktopCompanionMvp\ActivityReactionTable.cs`：`IsPart` 返回 `false`、`GetMultiplier` 返回 `0f`、`NoteStarted` 为空；全量未发现 `throw new NotSupportedException/NotImplementedException`，1586/1587 个 `.cs` 含 `{`，374 个文件小于 300 B。
- 因此本导出可用于 Unity 依赖图/场景搭建/资产引用恢复，**不能替代 `ai_emotion\reconstructed` 与 Ghidra 的真实逻辑**；若要让工程进入可编译状态，需要合入已有重建代码并为缺失 Unity API/包补桩。

## 5. 失败、限制与风险

1. **没有失败文件清单**：日志无 `Error`/`Exception`/`Failed` 行，导出进度完整走到 9,525/9,525，`Finished post-export` 正常；`/FailedFiles/View` 返回 404，因此无法从该页确认失败计数（0 失败为间接判断）。日志中出现的 `Warning` 是资产名（如 `Warning` 动画对象），不是错误。
2. **Shader 为 Dummy**：默认 `ShaderExportMode=Dummy`，117 个 `.shader` 是保留属性/回退信息的通用占位着色器，不是原始 shader 代码；材质外观可能与原游戏不同，需用真实 shader 或在 Unity 中重写/映射。
3. **IL2CPP 脚本为占位**：见 §4；不要直接把导出的 `.cs` 当作可运行逻辑。
4. **模型不是独立文件**：没有 `.fbx/.glb/.obj`；614 个 Mesh 以 YAML `.asset` 形式在 `Assets\Mesh`，可在 Unity 工程内引用，但无法直接交给 Blender 等外部 DCC。
5. **主场景巨大**：`DesktopCompanionMvp.unity` 约 238.6 MB，YAML 文本编辑/首次导入会明显耗时；`Loading.unity` 仅 6.5 KB。资产总量 6.72 GiB，首次 Unity 导入可能耗时较长。
6. **未验证**：本轮未启动原游戏、未在 Unity Editor 中打开该工程、未编译脚本；`AuxiliaryFiles\GameAssemblies` 的 79 个 DLL 保留作参考，并非 Unity 工程运行依赖。
7. **不完整依赖声明**：`Packages/manifest.json` 仅内置 modules；脚本引用的 UGUI/TMP/第三方包需后续补齐。
8. **属性模式**：Sprite 为 YAML 模式、Audio 为默认原生解码（全为 `.ogg`）、TextAsset 为 Parse 模式（10 个 `.txt` + 其他 `.txt`），后续若需不同类型可调整 AssetRipper 设置重新导出对应子集。

## 6. 产物索引与下一步建议

- 工程入口：`H:\F261216R3-rework\recon\export\DesktopHeartRebuild\ExportedProject`
- 场景：`Assets\_MainGame\Scenes\DesktopCompanionMvp.unity`、`Loading.unity`
- 动画：`Assets\AnimationClip`（678 `.anim`）、`Assets\AnimatorController`（10 `.controller`）
- 预制体：`Assets\GameObject`、`Assets\Resources\evoui`
- 贴图/音频：`Assets\Texture2D`（3,352 PNG）、`Assets\AudioClip` + `Assets\Resources`（1,915 OGG）
- 脚本占位：`Assets\Scripts\Assembly-CSharp`
- 原始日志与响应：`recon\tools\AssetRipper_2.0.0\run.log`、`export_response.txt`、`openapi.json`
- 统计脚本/结果：`recon\tools\collect_stats.py`、`recon\tools\export_stats.json`

下一步建议：
1. 在 Unity Hub 中以 **Unity 6000.0.67f1** 打开 `ExportedProject`，先不做脚本编译，仅查看场景/预制体/材质引用断链数量（可用 Package Manager 补包后再导入）。
2. 若目标是“可编译工程”：用 `ai_emotion\reconstructed` 覆盖 `Assets\Scripts\Assembly-CSharp` 中对应逻辑，或把占位脚本移出 `Assets`、改用程序集引用；为 UGUI/TMP 等补 `manifest.json` 依赖。
3. 若目标是重新出片/换皮：优先复用 `Texture2D`（3,352 张）、`AudioClip`（1,915 段）、`AnimationClip`（678 段）与 10 个控制器；材质 shader 用 Dummy 仅作占位，需替换。
4. 需要外部 DCC 模型时，可在 Unity 导入后对 `Assets\Mesh` 做二次导出，或用 AssetRipper 的 `PrimaryContent` 模式另导出一份（本轮未执行）。
