param(
  [ValidateSet('i386','x86_64')][string]$Cpu = 'i386',
  [string]$Lazbuild = '',
  [string]$Compiler = ''
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
if (-not $Lazbuild) {
  if (Test-Path -LiteralPath 'C:\Lazarus\lazbuild.exe') { $Lazbuild = 'C:\Lazarus\lazbuild.exe' }
  else { $Lazbuild = 'lazbuild' }
}
if (-not (Get-Command $Lazbuild -ErrorAction SilentlyContinue)) {
  throw 'lazbuild non trovato. Specificare -Lazbuild con il percorso della toolchain autorizzata.'
}
if (-not $Compiler) {
  $Compiler = Join-Path (Split-Path -Parent (Get-Command $Lazbuild).Source) 'fpc\3.2.2\bin\i386-win32\fpc.exe'
}
if (-not (Test-Path -LiteralPath $Compiler)) { throw "Compilatore non trovato: $Compiler" }
$targetOs = if ($Cpu -eq 'i386') { 'win32' } else { 'win64' }
New-Item -ItemType Directory -Force -Path (Join-Path $projectRoot "dist/$Cpu-$targetOs") | Out-Null
$configPath = Join-Path $projectRoot 'build/lazarus-config'
foreach ($project in @('src/FerrumMachina.lpi', 'src/ferrum_machina_m00.lpi', 'tests/fm_storage_tests.lpi', 'tests/fm_layout_tests.lpi', 'tests/fm_menu_tests.lpi', 'tests/fm_jobs_tests.lpi', 'tests/fm_job_forms_tests.lpi', 'tests/fm_board_tests.lpi', 'tests/fm_workspace_tests.lpi')) {
  & $Lazbuild "--pcp=$configPath" "--compiler=$Compiler" --build-all "--cpu=$Cpu" "--os=$targetOs" --widgetset=win32 --opt=-Xs (Join-Path $projectRoot $project)
  if ($LASTEXITCODE -ne 0) { throw "Build fallita: $project (codice $LASTEXITCODE)" }
}
Write-Host "Build pronta in dist/$Cpu-$targetOs. I test e la GUI vanno eseguiti separatamente."
