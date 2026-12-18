# Unity 引擎与重建工程汇总（ENGINE_AND_PROJECT）

生成时间：2026-12-18（Asia/Shanghai）  
范围：`H:\F261216R3-rework\recon\engines\**`、`H:\F261216R3-rework\recon\UnityProject\**`、本文件。原游戏目录与 `ai_emotion` 源目录未改动，未启动游戏。

## 1. Unity 6000.0.67f1 编辑器

| 项目 | 值 |
|---|---|
| 官方安装器 | `H:\F261216R3-rework\recon\engines\UnitySetup64-6000.0.67f1.exe` |
| 下载 URL | `https://download.unity3d.com/download_unity/78a1c2bbeb6a/Windows64EditorInstaller/UnitySetup64-6000.0.67f1.exe` |
| 代理 | `http://127.0.0.1:7897`（`curl.exe -x`；HEAD 200，`Content-Length: 4078656432`，`Accept-Ranges: bytes`，`Last-Modified: Thu, 29 Jan 2026 09:28:07 GMT`） |
| 下载状态 | **完成**。`curl -L -C - --retry 5`（从上一轮已下载的 366,678,016 字节断点续传），curl 退出码 0，最终大小 **4,078,656,432 字节**（3.80 GiB / 4.08 GB） |
| SHA-256 | `9753EAE480EFC5E03AF97BCFDD36E93B0184C359240B23286BB043DCA909700D` |
| PE 信息 | `FileVersion=6000.0.67.0`，`FileDescription=Unity 6000.0.67f1 Installer`；Authenticode **Valid**，签名者 `CN=Unity Technologies SF` |
| 静默安装命令 | `UnitySetup64-6000.0.67f1.exe /S /D=H:\F261216R3-rework\recon\engines\Unity6000.0.67f1`（`/D=` 为最后参数、路径无引号） |
| 安装结果 | **成功**（进程 PID 4144 启动后约 5 分钟退出；因进程句柄跨 shell 丢失，未取到退出码，以下产物验证通过） |
| 安装目录 | `H:\F261216R3-rework\recon\engines\Unity6000.0.67f1`，**46,374 个文件 / 7,771,104,225 字节（7.24 GiB）**，仅 `Editor\` 一个顶层目录 |
| Unity 可执行 | `H:\F261216R3-rework\recon\engines\Unity6000.0.67f1\Editor\Unity.exe`（286,632 字节）；`FileVersion=6000.0.67.7905730`，`ProductVersion=6000.0.67f1_78a1c2bbeb6a`（与 AssetRipper 记录的 revision 一致） |
| 关键文件抽查 | `Editor\Data\Managed\UnityEngine\UnityEngine.CoreModule.dll` 存在；`Editor\Data\PlaybackEngines\windowsstandalonesupport` 存在；`Editor\Data\Resources\PackageManager\BuiltInPackages\com.unity.modules.ai` 存在 |
| 备注 | 当前 shell 令牌 `IsAdmin=False`（未提升），但 NSIS 安装器仍成功写入 H 盘目标目录；未尝试启动 Unity GUI/编辑器，未做许可证激活。系统卸载注册表未见条目（可能写在 HKCU 或未登记），以 `Editor\Unity.exe` 实测为准。 |

## 2. Unity Hub 安装器

| 项目 | 值 |
|---|---|
| 原始 URL | `https://public-cdn.cloud.unity3d.com/hub/prod/UnityHubSetup.exe` → **HTTP 404**（已失效） |
| 实际使用 URL | `https://public-cdn.cloud.unity3d.com/hub/prod/UnityHubSetup-x64.exe`（经同一代理，HTTP 200，`Content-Length: 193,133,232`） |
| 保存路径 | `H:\F261216R3-rework\recon\engines\UnityHubSetup-x64.exe` |
| 大小 | **193,133,232 字节**（184.2 MiB） |
| SHA-256 | `2BD8B7086C0BC986F033A31B55BC5D1F5452D10CAB66B5F41C98AB5D84CABFA2` |
| 版本信息 | `FileVersion=3.22.6`，`FileDescription=The Official Unity Hub` |
| 状态 | 已下载，**未安装**（按任务要求） |

## 3. 重建 Unity 工程

- **工程路径**：`H:\F261216R3-rework\recon\UnityProject\DesktopHeartRebuild`（Unity Hub 打开这一层）
- **来源**：`H:\F261216R3-rework\recon\export\DesktopHeartRebuild\ExportedProject`，`robocopy /E /COPY:DAT /R:2 /W:2 /MT:16`（退出码 1 = 有文件复制成功，日志 `H:\F261216R3-rework\recon\UnityProject\robocopy.log`）。复制后与源逐项一致：**21,718 个文件 / 7,201,281,009 字节**。
- **当前总规模**：**21,725 个文件 / 7,201,336,300 字节（约 6.71 GiB）**；其中 `Assets/` **21,705 个文件 / 7,201,275,809 字节**。
- **顶层结构**：`Assets/`、`Packages/manifest.json`、`ProjectSettings/`（18 个文件）、`REBUILD_README.md`、新增的 `Assets/Scripts/Rebuild/`。
- **ProjectVersion.txt**（已补 revision 行）：
  ```
  m_EditorVersion: 6000.0.67f1
  m_EditorVersionWithRevision: 6000.0.67f1 (78a1c2bbeb6a)
  ```
- **Packages/manifest.json**：导出原样保留（合法 JSON，未改动；SHA-256 `FB39B2655697AB62B6D118FE8DD08174383140E892E3CC3AB807D56753ED6558`），仅 `com.unity.modules.*` 共 **31** 项（ai、androidjni、animation、assetbundle、audio、cloth、director、imageconversion、imgui、jsonserialize、particlesystem、physics、physics2d、screencapture、terrain、terrainphysics、tilemap、ui、uielements、umbra、unityanalytics、unitywebrequest、unitywebrequestassetbundle、unitywebrequestaudio、unitywebrequesttexture、unitywebrequestwww、vehicles、video、vr、wind、xr）。未声明 URP/TMP/InputSystem/VisualScripting/InferenceEngine 等包。
- **脚本桩**：`Assets/Scripts/Assembly-CSharp/` 下 **1,587 个占位 `.cs`**（AssetRipper 按 IL2CPP 元数据生成，方法体为空），分布命名空间：`DesktopCompanionMvp`(1132)、`ES3Types`(184)、`RootMotion.FinalIK`(96)、`RootMotion.Demos`(67)、`RootMotion`(38)、`ES3Internal`(28)、`Kirurobo`(6)、`UnityTemplateProjects`(1)，其余为空命名空间。
- **我们加入的 Rebuild 脚本**（`Assets/Scripts/Rebuild/`，共 6 个文件，均与 `ai_emotion\reconstructed` 源文件 SHA-256 一致）：

| 文件 | 字节 | SHA-256 | 作用 |
|---|---:|---|---|
| `EmotionEngine.cs` | 16,008 | `E459522B080284383CA5D71D06F61B3D0164B8B524647DBD8383B190B853AD95` | 情绪状态机、衰减、规则阈值/动作 |
| `TouchRouter.cs` | 3,810 | `8895D64A47802BFDF78AA5172C8BD4D799D8C8633907792A840A380133AC0FDE` | 触摸事件路由、重复窗口统计 |
| `TakeoverPolicy.cs` | 1,573 | `4948339BD00308B0DBF97D14CDB5CC6A67573F6AF95CAC9D51C5073D54DEDD05` | AI 接管/原生对话抑制判定 |
| `ChatCompletionsRequest.cs` | 5,895 | `736DE5400915FCC6783A173ACE44C1A74348438BE5979478D1FA042B2BD14ABD` | OpenAI Chat Completions 请求构造 |
| `Program.cs` | 18,259 | `BBF50FF8F9DCEF9406F2CAB205301392CB43AA41C555A5776C643B377AC680E5` | 无 Unity/无网络自检入口 |
| `DesktopHeart.Rebuild.asmdef` | 417 | — | 独立程序集定义（`noEngineReferences: true`、`autoReferenced: false`、`defineConstraints: ["DESKTOP_HEART_REBUILD"]`） |

- **类名/命名空间冲突**：**无**。我们的类型都在 `DesktopHeart.Reconstructed` 命名空间；1,587 个桩中无同名顶层类文件。
- **关键设计决定**：Rebuild 逻辑使用 `System.Text.Json`，而 Unity 工程未提供该程序集（`Assets/Plugins` 无 `System.Text.Json*.dll`，只有 `Newtonsoft.Json.dll`）。为不阻塞工程首次打开，asmdef 加了 `DESKTOP_HEART_REBUILD` 宏约束——未定义该宏时 Unity 跳过编译此程序集。
- **REBUILD_README.md**：已写入 `H:\F261216R3-rework\recon\UnityProject\DesktopHeartRebuild\REBUILD_README.md`（9,274 字节），说明工程组成、打开方式、asmdef/依赖处理、脚本桩替换方式（保留 `.cs.meta` 与类名）、已知限制（manifest 未声明第三方包、桩引用外部类型、未在 Unity 中实际导入验证等）。

## 4. 下一步

1. **许可证/激活**：安装 Unity Hub（`engines\UnityHubSetup-x64.exe`）或在 `Editor\Unity.exe` 首次启动时登录 Unity 账号激活个人/团队许可证；也可用 `Unity.exe -batchmode -quit -username <user> -password <pass> -serial <serial>`（或 `-manualLicenseFile`）。
2. **打开工程**：Unity Hub → Add project from disk → `H:\F261216R3-rework\recon\UnityProject\DesktopHeartRebuild`；或 `"H:\F261216R3-rework\recon\engines\Unity6000.0.67f1\Editor\Unity.exe" -projectPath "H:\F261216R3-rework\recon\UnityProject\DesktopHeartRebuild"`。核对 Hub 中编辑器版本指向 `engines\Unity6000.0.67f1`。
3. **首次导入**：等待资产导入并生成 `.meta`（约 6.7 GiB 资产，预计较久）；按 Console 报错补 `Packages/manifest.json` 包声明（URP、TextMeshPro、Input System、Visual Scripting、Inference Engine、Burst、Collections、Mathematics 等，与 `Assets/Plugins` 中的 DLL 版本匹配）。
4. **启用重建逻辑**：把 `System.Text.Json.dll`（netstandard2.0 及依赖）放入 `Assets/Plugins/Rebuild/`（或把副本改为 `Newtonsoft.Json`），然后在 Player Settings 的 Scripting Define Symbols 加入 `DESKTOP_HEART_REBUILD`（或删掉 asmdef 的 `defineConstraints`）。
5. **替换脚本桩**：按 `Assets/Scripts/Assembly-CSharp/` 中的同名桩逐个回填真实逻辑，保持文件名/类名/`.meta` 不变；把 `DesktopHeart.Reconstructed` 的 `EmotionEngine`/`TouchRouter`/`TakeoverPolicy`/`ChatCompletionsRequest` 接入对应游戏脚本。
6. **配置场景**：检查 `ProjectSettings/EditorBuildSettings.asset` 与 `Assets/_MainGame` 下场景，重新设置 Build Settings 场景列表后再做 Play/打包验证。
7. **可选**：离线先跑自检：`H:\tools\dotnet6\dotnet.exe run --project H:\F261216R3-rework\ai_emotion\reconstructed\DesktopHeart.Reconstructed.csproj`（源目录只读，仅运行不改动）。

## 5. 状态

- **总体：ok**（下载、安装、工程组装、文档均完成）。
- 未做项（按任务边界）：未安装 Unity Hub、未激活许可证、未启动 Unity/游戏、未在 Unity 内实测导入与编译、未修改占位脚本、未改 `ai_emotion` 源文件。
