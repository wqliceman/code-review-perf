# 在本地安装已下载的版本。只操作 code-review-perf 目录，不联网。
[CmdletBinding()]
param(
    [switch]$Update,
    [string]$UserHome = $HOME
)
$ErrorActionPreference = 'Stop'
$name = 'code-review-perf'
$source = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "skills/$name")).Path
foreach ($item in 'SKILL.md','agents/openai.yaml','references','assets','evals/review-scenarios.json') {
    if (!(Test-Path -LiteralPath (Join-Path $source $item))) { throw "文件不完整，请重新解压完整的发行包。缺少 $item" }
}
if (!(Select-String -LiteralPath "$source/SKILL.md" -Pattern '^name: code-review-perf$' -Quiet)) {
    throw '技能标识不匹配。'
}
$root = (Resolve-Path -LiteralPath $UserHome).Path
$codexHome = if ($env:CODEX_HOME -and !$PSBoundParameters.ContainsKey('UserHome')) {
    [IO.Path]::GetFullPath($env:CODEX_HOME)
} else { Join-Path $root '.codex' }
$roots = @((Join-Path $root '.agents'), $codexHome) | Select-Object -Unique
$installed = @($roots | Where-Object { Test-Path -LiteralPath (Join-Path $_ "skills/$name") })
if ($installed.Count -gt 1) { throw '已有两个同名入口。请核实个人修改并只保留一个，再更新。' }
$base = if ($installed.Count) { $installed[0] } else { $roots[0] }
$skills = [IO.Path]::GetFullPath((Join-Path $base 'skills'))
$target = Join-Path $skills $name
if ($installed.Count -and !$Update) { throw "已存在 $target 。确认更新时运行 .\install.ps1 -Update" }
if ($installed.Count) {
    $old = Get-Item -LiteralPath $target -Force
    if (!$old.PSIsContainer -or $old.FullName -ne $target -or ($old.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
        (Test-Path -LiteralPath "$target/.git") -or !(Test-Path -LiteralPath "$target/SKILL.md" -PathType Leaf)) {
        throw "目标不是普通技能目录，请手动核对 $target"
    }
    if ($source -eq $target -or $source.StartsWith($target + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
        throw '请在已安装技能目录之外解压并运行。'
    }
}
$work = [IO.Path]::GetFullPath((Join-Path $base 'skill-backups'))
foreach ($folder in $base,$skills,$work) {
    if (Test-Path -LiteralPath $folder) {
        if ((Get-Item -LiteralPath $folder -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "请先核实链接目录 $folder"
        }
    } else { New-Item -ItemType Directory -Path $folder | Out-Null }
}
$id = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$stage = Join-Path $work "$name-$id-new"
$backup = Join-Path $work "$name-$id"
if ((Test-Path -LiteralPath $stage) -or (Test-Path -LiteralPath $backup)) { throw '暂存路径已占用，请稍后重试。' }
Copy-Item -LiteralPath $source -Destination $stage -Recurse
if ((Resolve-Path -LiteralPath $stage).Path -ne $stage) { throw '暂存路径异常。' }
if ($installed.Count) {
    Move-Item -LiteralPath $target -Destination $backup
}
try {
    if (Test-Path -LiteralPath $target) { throw '安装目录已被占用。' }
    Move-Item -LiteralPath $stage -Destination $target
} catch {
    if (!(Test-Path -LiteralPath $target) -and (Test-Path -LiteralPath $backup) -and (Resolve-Path -LiteralPath $backup).Path -eq $backup) {
        Move-Item -LiteralPath $backup -Destination $target
    }
    throw
}
# 管道可能在首条输出后停止，替换完成前不要输出。
if ($installed.Count) { Write-Output "旧版已备份到 $backup" }
Write-Output "安装完成 $target"
Write-Output '在 Codex 中输入 $code-review-perf 。若列表尚未刷新，请重启 Codex。'
