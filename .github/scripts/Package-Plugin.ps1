$ErrorActionPreference = 'Stop'
$m = Get-Content -Raw Avarice/Avarice.json | ConvertFrom-Json
$version = '2.2.0.15'
$dllPath = Join-Path $PWD 'build/Avarice.dll'
$a = [Reflection.AssemblyName]::GetAssemblyName($dllPath)
if ($a.Name -cne 'Avarice' -or $a.Version.ToString() -cne $version -or $m.AssemblyVersion -cne $version -or $m.InternalName -cne 'Avarice' -or [int]$m.DalamudApiLevel -ne 15) { throw 'Plugin identity/version/API mismatch.' }
$archives = @(Get-ChildItem -LiteralPath (Join-Path $PWD 'build') -Filter latest.zip -Recurse)
if ($archives.Count -ne 1) { throw "Expected one SDK latest.zip, found $($archives.Count)." }
$unpack = [IO.Path]::GetFullPath((Join-Path $env:RUNNER_TEMP 'avarice-sdk-unpack'))
$stage = [IO.Path]::GetFullPath((Join-Path $env:RUNNER_TEMP 'avarice-final-package'))
[void][IO.Directory]::CreateDirectory($unpack)
[void][IO.Directory]::CreateDirectory($stage)
$arc = [IO.Compression.ZipFile]::OpenRead($archives[0].FullName)
try {
    foreach ($entry in $arc.Entries) {
        $resolved = [IO.Path]::GetFullPath((Join-Path $unpack $entry.FullName))
        if (-not $resolved.StartsWith($unpack + [IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase)) { throw 'Unsafe SDK package path.' }
    }
} finally { $arc.Dispose() }
Expand-Archive -LiteralPath $archives[0].FullName -DestinationPath $unpack -Force
foreach ($file in Get-ChildItem -LiteralPath $unpack -File -Recurse) {
    $relative = [IO.Path]::GetRelativePath($unpack,$file.FullName)
    if ($file.Extension -eq '.pdb' -or $file.Name -match '^(Dalamud.*|FFXIVClientStructs|InteropGenerator.Runtime|Lumina.*|Newtonsoft.Json)\.dll$') { continue }
    $target = [IO.Path]::GetFullPath((Join-Path $stage $relative))
    if (-not $target.StartsWith($stage + [IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase)) { throw 'Invalid package destination.' }
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target))
    Copy-Item -LiteralPath $file.FullName -Destination $target -Force
}
[IO.File]::WriteAllText((Join-Path $stage 'Avarice.json'),(ConvertTo-Json $m -Depth 20) + [char]10,[Text.UTF8Encoding]::new($false))
Copy-Item -LiteralPath LICENCE.md,README.md -Destination $stage -Force
$notes = "Based on PunishXIV/Avarice v2.2.0.13 (b126379aa6958eded03d57a27c317dcd7d76ca93)." + [char]10 +
    "Original Avarice authors and BSD-3-Clause notice are preserved in LICENCE.md." + [char]10 +
    "Dependencies: PunishLib at 96c0cefa8ebf948b3d3d71d85994c61dc8430b5c; ECommons 3.2.1.15; CsvHelper 33.0.1; Pictomancy 1.0.9. Versions are unchanged from the v13 project." + [char]10
[IO.File]::WriteAllText((Join-Path $stage 'DEPENDENCIES.txt'),$notes,[Text.UTF8Encoding]::new($false))
foreach ($required in @('Avarice.dll','Avarice.json','ECommons.dll','PunishLib.dll','Pictomancy.dll','CsvHelper.dll','res/AutoDetectTankRadius.csv','res/avarice_icon.png','LICENCE.md')) {
    if (-not (Test-Path -LiteralPath (Join-Path $stage $required))) { throw "Missing package file: $required" }
}
$hash = (Get-FileHash -LiteralPath $dllPath -Algorithm SHA256).Hash
if ((Get-FileHash -LiteralPath (Join-Path $stage 'Avarice.dll') -Algorithm SHA256).Hash -cne $hash) { throw 'SDK package DLL differs from verified build.' }
New-Item -ItemType Directory -Force artifacts | Out-Null
$zipPath = Join-Path $PWD 'artifacts/latest.zip'
[IO.Compression.ZipFile]::CreateFromDirectory($stage,$zipPath)
$report = [ordered]@{
    Name = 'Avarice'; Version = $version; SourceCommit = (git rev-parse HEAD)
    BaseVersion = '2.2.0.13'; BaseCommit = 'b126379aa6958eded03d57a27c317dcd7d76ca93'
    ConfigSchemaAndUiPreserved = $true; OtherJobRulesPreserved = $true
    ViperUsesNativeStateBeforeRSR = $true; WrathIntegrationAdded = $false
    ZipSHA256 = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash
    DllSHA256 = $hash; InGameTested = $false; GameFpsMeasured = $false
}
[IO.File]::WriteAllText((Join-Path $PWD 'artifacts/build-manifest.json'),(ConvertTo-Json -InputObject @($m) -Depth 20) + [char]10,[Text.UTF8Encoding]::new($false))
$report | ConvertTo-Json | Set-Content -Encoding utf8 artifacts/validation-report.json
git archive --format=zip -o artifacts/source.zip HEAD
if ($LASTEXITCODE -ne 0) { throw 'Source archive failed.' }
Write-Host ($report | ConvertTo-Json -Compress)
