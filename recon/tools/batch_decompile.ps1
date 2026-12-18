#requires -Version 5.1
<#
Batch-decompile selected DesktopCompanionMvp methods from GameAssembly.dll (IL2CPP, Unity 6000.0.67f1, PE x64, image base 0x180000000).
Two engines:
  -Mode rea      : REA CLI (rea-agents 6.9.0, Ghidra provider) per function; needs a pre-analyzed Ghidra project.
  -Mode headless : Ghidra analyzeHeadless + DecompileSelected.java, one JVM for the whole list (faster after import).
  -Mode plan     : only build worklist + print commands (no Ghidra run).

Examples:
  # 1) build project once (10-30+ min, see howto) then:
  $env:REA_GHIDRA_PROJECT_PATH='H:\ghidra\proj\desktopheart.gpr'
  $env:REA_GHIDRA_PROGRAM_NAME='GameAssembly.dll'
  $env:REA_GHIDRA_STARTUP_TIMEOUT_MS='1800000'
  .\batch_decompile.ps1 -Mode rea -Classes CharacterTouchController,CharacterReactionController,CharacterExpressionController,CharacterGazeController,AffectionLevelController -OutDir H:\F261216R3-rework\recon\decompiled\ghidra

  # 2) headless batch on an existing project
  .\batch_decompile.ps1 -Mode headless -ProjectName desktopheart -Classes CharacterTouchController -OutDir ...\ghidra
#>
[CmdletBinding()]
param(
  [ValidateSet('rea','headless','plan')][string]$Mode = 'plan',
  [string[]]$Classes = @(),
  [string]$ClassRegex = '',
  [string]$Seeds = '',
  [switch]$AllGame,
  [switch]$IncludeCompiler,
  [int]$MaxFunctions = 0,
  [string]$WorkDir = 'H:\F261216R3-rework\recon\tools\decompile',
  [string]$Worklist = '',
  [string]$OutDir = 'H:\F261216R3-rework\recon\decompiled\ghidra',
  [string]$Evidence = 'H:\F261216R3-rework\evidence\F261216R3-il2cpp-evidence.json',
  [string]$GameAssembly = 'H:\F261216R3\F261216R3\デスクトップハート_～PCに住んでる、お着替えっちな彼女～\デスクトップハート ～PCに住んでる、お着替えっちな彼女～\GameAssembly.dll',
  [string]$ReaMjs = 'H:\rea-tools\rea\node_modules\rea-agents\scripts\rea.mjs',
  [string]$Node = 'H:\rea-tools\node-v24.22.3-win-x64\node.exe',
  [string]$Python = 'python',
  [string]$GhidraHome = 'H:\ghidra\ghidra_12.2_PUBLIC',
  [string]$JavaHome = 'H:\ghidra\jdk-21.0.13+9',
  [string]$ProjectDir = 'H:\ghidra\proj',
  [string]$ProjectName = 'desktopheart',
  [string]$ProgramName = 'GameAssembly.dll',
  [int]$StartupTimeoutSec = 1800,
  [int]$PerCallTimeoutSec = 420,
  [int]$HeadlessTimeoutSec = 3600,
  [switch]$CreateProject,
  [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
function Say($m) { Write-Host ("[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $m) }
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
if (-not $Worklist) { $Worklist = Join-Path $WorkDir ('worklist_' + (Get-Date -Format 'yyyyMMdd_HHmmss') + '.tsv') }

# ---------- 1) worklist ----------
if (-not (Test-Path -LiteralPath $Worklist)) {
  $py = Join-Path $WorkDir 'make_ghidra_worklist.py'
  $pyArgs = @($py, '--evidence', $Evidence, '-o', $Worklist)
  if ($Classes.Count -gt 0) { $pyArgs += @('--classes', ($Classes -join ',')) }
  if ($ClassRegex) { $pyArgs += @('--class-regex', $ClassRegex) }
  if ($Seeds) { $pyArgs += @('--seeds', $Seeds) }
  if ($AllGame) { $pyArgs += '--all-game' }
  if ($IncludeCompiler) { $pyArgs += '--include-compiler' }
  if ($MaxFunctions -gt 0) { $pyArgs += @('--max-functions', "$MaxFunctions") }
  Say "building worklist: python $($pyArgs[1..($pyArgs.Count-1)] -join ' ')"
  & $Python @pyArgs
  if ($LASTEXITCODE -ne 0) { throw "worklist generation failed ($LASTEXITCODE)" }
}
$items = @(Import-Csv -LiteralPath $Worklist -Delimiter "`t")
if ($MaxFunctions -gt 0 -and $items.Count -gt $MaxFunctions) { $items = $items[0..($MaxFunctions-1)] }
$addrList = @($items | ForEach-Object { $_.address })
Say "worklist=$Worklist functions=$($items.Count) classes=$(($items | Select-Object -ExpandProperty class -Unique).Count)"
if ($items.Count -eq 0) { throw "empty worklist: check -Classes names against METHOD_INDEX.md" }

# ---------- 2) plan ----------
function Show-Plan {
  Say "--- PLAN (no Ghidra started) ---"
  Say "cold import/analysis: $GhidraHome\support\analyzeHeadless.bat $ProjectDir $ProjectName -import `"$GameAssembly`" -analysisTimeoutPerFile 1800"
  Say "rea per-function: `$env:REA_GHIDRA_PROJECT_PATH='$ProjectDir\$ProjectName.gpr'; `$env:REA_GHIDRA_PROGRAM_NAME='$ProgramName'; `$env:REA_GHIDRA_STARTUP_TIMEOUT_MS='$($StartupTimeoutSec*1000)'; & `"$Node`" `"$ReaMjs`" decompile `"$GameAssembly`" --procedure ram:0x<VA> --provider ghidra --format json"
  Say "headless: `"$GhidraHome\support\analyzeHeadless.bat`" `"$ProjectDir`" `"$ProjectName`" -process `"$ProgramName`" -noanalysis -readOnly -scriptPath `"$WorkDir`" -postScript DecompileSelected.java `"$Worklist`" `"$OutDir`""
  Say "first function can take 10+ min (cold import+analysis); do not kill before -StartupTimeoutSec=$StartupTimeoutSec."
  Say "estimated: rea ~3-8 s/function warm; $($items.Count) functions => ~$([math]::Round($items.Count*5/60,1)) min warm."
}

# ---------- 3) engines ----------
if ($Mode -eq 'plan') { Show-Plan; return }

if ($Mode -eq 'rea') {
  if (-not $env:REA_GHIDRA_PROJECT_PATH) {
    $env:REA_GHIDRA_PROJECT_PATH = Join-Path $ProjectDir "$ProjectName.gpr"
    Say "REA_GHIDRA_PROJECT_PATH unset -> using $env:REA_GHIDRA_PROJECT_PATH (set it explicitly if your project differs)"
  }
  if (-not $env:REA_GHIDRA_PROGRAM_NAME) { $env:REA_GHIDRA_PROGRAM_NAME = $ProgramName }
  if (-not $env:REA_GHIDRA_STARTUP_TIMEOUT_MS) { $env:REA_GHIDRA_STARTUP_TIMEOUT_MS = "$($StartupTimeoutSec*1000)" }
  if (-not (Test-Path -LiteralPath $env:REA_GHIDRA_PROJECT_PATH)) { throw "REA_GHIDRA_PROJECT_PATH not found: $env:REA_GHIDRA_PROJECT_PATH (run -CreateProject or -Mode headless first)" }
  $log = Join-Path $WorkDir ("rea_batch_{0}.log" -f (Get-Date -Format 'yyyyMMdd_HHmmss'))
  $ok = 0; $bad = 0; $i = 0
  foreach ($it in $items) {
    $i++
    $safe = ($it.class -replace '[^A-Za-z0-9_.`]', '_') + '__' + ($it.method -replace '[^A-Za-z0-9_.`]', '_') + '_' + ($it.address -replace '^0x', '')
    $of = Join-Path $OutDir ($safe + '.rea.json')
    if (Test-Path -LiteralPath $of) { Say "[$i/$($items.Count)] skip existing $safe"; continue }
    Say "[$i/$($items.Count)] $($it.class)::$($it.method) @ $($it.address)"
    if ($DryRun) { continue }
    $proc = Start-Process -FilePath $Node -ArgumentList @("`"$ReaMjs`"", 'decompile', "`"$GameAssembly`"", '--procedure', "ram:$($it.address)", '--provider', 'ghidra', '--format', 'json') -RedirectStandardOutput $of -RedirectStandardError ($of + '.err') -PassThru -NoNewWindow
    if (-not $proc.WaitForExit($PerCallTimeoutSec * 1000)) { try { $proc.Kill() } catch {}; Add-Content $log "TIMEOUT $safe"; $bad++; continue }
    $txt = Get-Content -LiteralPath $of -Raw -ErrorAction SilentlyContinue
    if ($proc.ExitCode -eq 0 -and $txt -and $txt -match '"ok"\s*:\s*true') { $ok++ } else { Add-Content $log "FAIL($($proc.ExitCode)) $safe :: $((Get-Content ($of + '.err') -Raw -ErrorAction SilentlyContinue) -replace '\s+',' ')"; $bad++ }
  }
  Say "rea batch done: ok=$ok failed=$bad log=$log"
  return
}

if ($Mode -eq 'headless') {
  $ah = Join-Path $GhidraHome 'support\analyzeHeadless.bat'
  if (-not (Test-Path -LiteralPath $ah)) { throw "analyzeHeadless.bat not found under $GhidraHome" }
  $env:JAVA_HOME = $JavaHome
  $env:PATH = "$JavaHome\bin;$env:PATH"
  if ($CreateProject) {
    $gpr = Join-Path $ProjectDir "$ProjectName.gpr"
    if (Test-Path -LiteralPath $gpr) { Say "project already exists: $gpr (skip import)" }
    else {
      Say "IMPORT+ANALYZE (first cold import of 53.5MB DLL can take 10-30+ min; timeout ${HeadlessTimeoutSec}s)"
      & $ah $ProjectDir $ProjectName -import $GameAssembly -analysisTimeoutPerFile 1800 2>&1 | Tee-Object -FilePath (Join-Path $WorkDir 'ghidra_import.log')
      if ($LASTEXITCODE -ne 0) { throw "Ghidra import failed ($LASTEXITCODE), see ghidra_import.log" }
    }
  }
  Say "batch decompile to $OutDir (timeout ${HeadlessTimeoutSec}s, headless/readOnly)"
  $args2 = @($ProjectDir, $ProjectName, '-process', $ProgramName, '-noanalysis', '-readOnly', '-scriptPath', $WorkDir, '-postScript', 'DecompileSelected.java', $Worklist, $OutDir)
  $p = Start-Process -FilePath $ah -ArgumentList $args2 -PassThru -NoNewWindow -RedirectStandardOutput (Join-Path $WorkDir 'ghidra_batch_stdout.log') -RedirectStandardError (Join-Path $WorkDir 'ghidra_batch_stderr.log')
  if (-not $p.WaitForExit($HeadlessTimeoutSec * 1000)) { try { $p.Kill() } catch {}; throw "Ghidra headless exceeded ${HeadlessTimeoutSec}s; check ghidra_batch_stdout.log" }
  Say "headless exit=$($p.ExitCode); output files: $((Get-ChildItem $OutDir -Filter '*.c' -ErrorAction SilentlyContinue | Measure-Object).Count)"
}
