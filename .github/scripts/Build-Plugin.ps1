$ErrorActionPreference = 'Stop'
python .github/scripts/Verify-Base.py
if ($LASTEXITCODE -ne 0) { throw 'Baseline verification failed.' }
dotnet run --project tests/ViperChecks.csproj -c Release
if ($LASTEXITCODE -ne 0) { throw 'Viper rule checks failed.' }
git submodule update --init --depth=1 -- PunishLib
if ($LASTEXITCODE -ne 0) { throw 'Cannot restore pinned PunishLib.' }
$expected = '96c0cefa8ebf948b3d3d71d85994c61dc8430b5c'
if ((git -C PunishLib rev-parse HEAD) -cne $expected) { throw 'Unexpected PunishLib revision.' }
$dir = Join-Path $env:RUNNER_TEMP 'dalamud'
$zip = Join-Path $env:RUNNER_TEMP 'dalamud.zip'
Invoke-WebRequest 'https://goatcorp.github.io/dalamud-distrib/latest.zip' -OutFile $zip
Expand-Archive -LiteralPath $zip -DestinationPath $dir -Force
if ([Reflection.AssemblyName]::GetAssemblyName((Join-Path $dir 'Dalamud.dll')).Version.Major -ne 15) { throw 'Expected API 15.' }
$env:DALAMUD_HOME = $dir
$build = Join-Path $PWD 'build'
dotnet build Avarice/Avarice.csproj -c Release "-p:DalamudLibPath=$dir/" -p:Platform=x64 -p:DebugType=None -p:DebugSymbols=false -o $build
if ($LASTEXITCODE -ne 0) { throw 'Build failed.' }
Get-ChildItem -LiteralPath $build -Recurse -Filter '*.zip' | Select-Object FullName,Length | Format-Table
& ./.github/scripts/Package-Plugin.ps1
