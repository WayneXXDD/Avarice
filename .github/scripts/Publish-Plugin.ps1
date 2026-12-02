$ErrorActionPreference = 'Stop'
if ($env:GITHUB_REPOSITORY -cne 'WayneXXDD/Avarice' -or $env:GITHUB_REF -cne 'refs/heads/master') { throw 'Unexpected publication target.' }
function Run-Git([string[]]$Arguments) { & git.exe @Arguments; if ($LASTEXITCODE -ne 0) { throw "Git failed: $($Arguments[0])" } }
$m = @(Get-Content -Raw artifacts/build-manifest.json | ConvertFrom-Json)[0]
$feed = [IO.Path]::GetFullPath((Join-Path $env:RUNNER_TEMP 'avarice-feed'))
$tempRoot = [IO.Path]::GetFullPath($env:RUNNER_TEMP).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
if (-not $feed.StartsWith($tempRoot,[StringComparison]::OrdinalIgnoreCase)) { throw 'Invalid distribution workspace.' }
$remote = git.exe ls-remote --heads origin refs/heads/plugin-repo
if ($LASTEXITCODE -ne 0) { throw 'Cannot read distribution branch.' }
if ($remote) {
    Run-Git @('fetch','--depth=1','origin','refs/heads/plugin-repo')
    Run-Git @('worktree','add','--detach',$feed,'FETCH_HEAD')
} else {
    Run-Git @('worktree','add','--detach',$feed,'HEAD')
    Run-Git @('-C',$feed,'switch','--orphan','plugin-repo')
}
$previous = Join-Path $feed 'build-manifest.json'
if (Test-Path -LiteralPath $previous) {
    $old = @(Get-Content -Raw $previous | ConvertFrom-Json)[0]
    if ([version]$old.AssemblyVersion -gt [version]$m.AssemblyVersion) { throw 'Refusing a downgrade.' }
}
$folder = Join-Path $feed 'plugins/Avarice'
New-Item -ItemType Directory -Force $folder | Out-Null
Copy-Item -LiteralPath artifacts/latest.zip -Destination (Join-Path $folder 'latest.zip') -Force
foreach ($name in @('build-manifest.json','validation-report.json','source.zip')) {
    Copy-Item -LiteralPath (Join-Path 'artifacts' $name) -Destination (Join-Path $feed $name) -Force
}
Run-Git @('-C',$feed,'config','user.name','github-actions[bot]')
Run-Git @('-C',$feed,'config','user.email','41898282+github-actions[bot]@users.noreply.github.com')
Run-Git @('-C',$feed,'add','--','build-manifest.json','validation-report.json','source.zip','plugins/Avarice/latest.zip')
git.exe -C $feed diff --cached --quiet
if ($LASTEXITCODE -eq 0) { Write-Host 'Already current.'; exit 0 }
if ($LASTEXITCODE -ne 1) { throw 'Cannot inspect package changes.' }
Run-Git @('-C',$feed,'commit','-m',"Publish Avarice $($m.AssemblyVersion) from v13 baseline")
Run-Git @('-C',$feed,'push','origin','HEAD:refs/heads/plugin-repo')
