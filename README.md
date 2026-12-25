# code-review-perf

**代码深度评审与性能优化** · Code Review & Performance · 当前源码 v1.0.5 · [最新发行版](https://github.com/wqliceman/code-review-perf/releases/latest) · [查看技能](skills/code-review-perf/SKILL.md)

用它评审一次 Git 变更、排查网关长时间运行后的异常，或在发布前判断证据是否充分。每个发现都要说明触发条件、实际后果、代码依据和验证办法。评审的结果可以是先修、先测、保留现状或暂缓。

可以单独使用，也可以和 [product-requirements](https://github.com/wqliceman/product-requirements) 配合，按同一组需求编号验证实现。新电脑可在[安装](#安装)中一次装好两个技能。

**默认只读。** 初次使用可以直接复制下面的请求。需要修改代码时，请明确允许修改的范围。

```text
$code-review-perf 只读评审当前工作区改动。优先检查会导致数据错误、服务中断
或长期资源增长的问题。给出文件和行号、触发路径、已有保护和最小验证办法。
没有充分证据的问题单独列出，不改文件，不启动服务。
```

[安装](#安装) · [验证安装](#验证安装) · [使用示例](#使用示例) · [怎样读评审结论](#怎样读评审结论) · [升级和回退](#升级和回退) · [团队分发](#团队分发) · [常见问题](#常见问题)

## 适合哪些工作

| 任务 | 优先检查 | 期望得到的结果 |
| --- | --- | --- |
| 工作区、提交或 PR 快评 | 实际差异、调用方、测试与已有问题 | 本次引入的风险和可定位的证据 |
| 模块或架构复评 | 状态归属、重复机制、跨模块依赖、兼容边界 | 哪些可简化，哪些稳定路径应保留 |
| 长稳与故障恢复 | 内存、连接、后台任务、队列、水位、断线重连、退出 | 影响范围、恢复条件、需要补测的工况 |
| 性能优化 | 负载是否可比，是否靠少做工作换取表面提速 | 收益假设、对照方法、保护指标及停止条件 |
| 产品功能取舍 | 实际需求、现有能力、同类产品的默认行为与异常处理 | 是否值得做，最小方案及长期代价 |
| 发布与历史整改复核 | 候选提交、制品、原验收条件、未覆盖环境 | 可放行范围、阻断项与解除条件 |

内置 Go、C#/.NET、Vue/TypeScript 和工业网关专项参考。其他技术栈也能使用通用的证据核查流程。只做普通功能开发或纯视觉调整时，无需启动完整评审。

复评沿用原编号，区分重复报告、回归和待验项。发布前对照已交付基线与候选变化，分别判断各目标包的必验条件。

## 安装

### WorkBuddy 和其他客户端

同一个客户端只装一份。先在「已安装」中查找 `code-review-perf` 或「代码深度评审与性能优化」，已有个人修改时先备份。两个包使用相同的参考文档、模板和复验场景，无需运行安装脚本。

| 客户端 | 下载最新版 | 安装步骤 |
| --- | --- | --- |
| WorkBuddy 桌面端 | [code-review-perf-workbuddy.zip](https://github.com/wqliceman/code-review-perf/releases/latest/download/code-review-perf-workbuddy.zip) | 在「专家·技能·连接器」→「技能」→「添加技能」→「上传技能」选择 ZIP，在「已安装」中确认已启用。 |
| Codex 及其他支持 Agent Skills 的客户端 | [code-review-perf.zip](https://github.com/wqliceman/code-review-perf/releases/latest/download/code-review-perf.zip) | 解压后将 `code-review-perf` 整个文件夹放入客户端的用户技能目录。Codex 可用 `~/.agents/skills/`。 |

Windows 上也可手动安装 WorkBuddy 专用包。解压到 `%USERPROFILE%\.workbuddy\skills\`，确认入口为 `code-review-perf\SKILL.md`，打开已安装列表核对。界面导入和手动解压任选其一。

新建对话，选择技能或直接发送下面的问题。下文示例中的 `$` 前缀是 Codex 的调用方式，其他客户端可直接点名技能。

```text
请用 code-review-perf，参考 references/performance.md。只知道接口耗时翻倍，能认定是 CPU 热点吗？请给出一个最小验证办法，不运行测试。
```

应区分排队、外部依赖与计算成本，明确哪些仍需测量。 若资料无法读取，请检查目录是否多套了一层。可从[同一发行页](https://github.com/wqliceman/code-review-perf/releases/latest)下载 `SHA256SUMS`，用 `Get-FileHash 文件名 -Algorithm SHA256` 核对对应行。不要把源码包或带版本号的脚本安装包上传到 WorkBuddy。

[WorkBuddy 安装说明](https://www.workbuddy.cn/docs/workbuddy/From-Beginner-to-Expert-Guide/Function-Description/Skills-Market) · [Agent Skills 规范](https://agentskills.io/specification)

### Codex 双技能固定版本安装

下列固定版本命令和校验值对应已发布的安装包。使用本地源码时，以 `skills/code-review-perf/SKILL.md` 中的版本为准，核对本地修改后从仓库根目录执行 `.\install.ps1 -Update`。

两个技能独立发布，只装一个也能使用。以下方式任选一种，每台电脑执行一次。已在项目里安装过时，先检查项目目录，避免与用户级入口重复。已有旧版请看[升级和回退](#升级和回退)，无需先卸载。

| 使用场景 | 安装方法 |
| --- | --- |
| 直接把提示词发给同事 | [在 Codex 中安装](#在-codex-中安装) |
| 已有 Node.js 和 Git | [用 npx 安装](#用-npx-安装) |
| Windows 电脑，无需 Node.js 或 Git | [PowerShell 在线安装](#powershell-在线安装) |
| macOS 或 Linux，已有 Git | [用 Git 安装](#用-git-安装) |
| 内网或离线电脑 | [下载离线包](#下载离线包) |
| 只想在某个项目启用 | [手动复制](#手动复制) |

### 在 Codex 中安装

复制下面整段到新电脑的 Codex 对话框。只装一个时，保留对应的链接。

```text
使用 $skill-installer 从下面的 GitHub 链接安装用户级技能，按链接固定版本。
先检查用户目录和当前项目，已有同名技能就跳过并报告版本，不覆盖个人修改。
安装完整目录，完成后核对技能名称、版本、路径和加载状态，不修改业务项目。

https://github.com/wqliceman/product-requirements/tree/v1.1.4/skills/product-requirements
https://github.com/wqliceman/code-review-perf/tree/v1.0.5/skills/code-review-perf
```

### 用 npx 安装

适合首次安装。在终端运行需要的那一行，两行都执行就装齐。命令使用 [Skills CLI](https://github.com/vercel-labs/skills)，`-g` 安装到当前用户，`-a codex` 指定 Codex，`-y` 自动确认。**已有同名目录或个人修改时请跳过该行。** Windows 若限制 `npx.ps1`，可将行首改成 `npx.cmd`。

```sh
npx -y skills@1.11.0 add https://github.com/wqliceman/product-requirements/tree/v1.1.4/skills/product-requirements -g -a codex -y
npx -y skills@1.11.0 add https://github.com/wqliceman/code-review-perf/tree/v1.0.5/skills/code-review-perf -g -a codex -y
```

### PowerShell 在线安装

在 Windows PowerShell 5.1 或 PowerShell 7 中粘贴整段。按固定版本从本页列出的两个公开仓库下载 ZIP，校验通过后调用各自的安装脚本。已存在的用户级目录会跳过。只装一个时，删除另一个技能的 `@{ Name = ... }` 行。

```powershell
$packages = @(
    @{ Name = 'product-requirements'; Tag = 'v1.1.4'; SHA256 = 'f9232ced7606ceee8cc30f8deb64003f6a68ecf5c120c835ec624e9917a1d1ac' }
    @{ Name = 'code-review-perf'; Tag = 'v1.0.5'; SHA256 = '452e918b3bb650895e3b98b41c05c4e0772524b3e93d4efa4fcc8cb837c735bc' }
)
$work = New-Item -ItemType Directory -Path (Join-Path $env:TEMP ([guid]::NewGuid().ToString()))
$codexDir = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { "$HOME\.codex" }
foreach ($pkg in $packages) {
    $name = $pkg.Name
    $tag = $pkg.Tag
    if ((Test-Path -LiteralPath "$HOME\.agents\skills\$name") -or (Test-Path -LiteralPath "$codexDir\skills\$name")) {
        Write-Output "已有 $name，跳过"
        continue
    }
    $zip = "$work\$name-$tag.zip"
    $url = "https://github.com/wqliceman/$name/releases/download/$tag/$name-$tag.zip"
    Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip -ErrorAction Stop
    if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $pkg.SHA256) { throw "$name 校验失败" }
    Expand-Archive -LiteralPath $zip -DestinationPath "$work\$name" -ErrorAction Stop
    & "$work\$name\install.ps1"
}
```

### 用 Git 安装

在 macOS 或 Linux 的 Bash、Zsh 中粘贴整段。只装一个时，在 `for item in` 后保留对应的 `名称:版本`。脚本检出指定标签，只复制技能目录，跳过已有入口。

```sh
(
  set -eu
  dest="$HOME/.agents/skills"
  tmp=$(mktemp -d)
  for item in product-requirements:v1.1.4 code-review-perf:v1.0.5; do
    name=${item%:*}
    tag=${item#*:}
    if [ -e "$dest/$name" ] || [ -L "$dest/$name" ] || [ -e "${CODEX_HOME:-$HOME/.codex}/skills/$name" ]; then
      echo "已有 $name，跳过"
      continue
    fi
    git clone --quiet --depth 1 --branch "$tag" "https://github.com/wqliceman/$name.git" "$tmp/$name"
    test -f "$tmp/$name/skills/$name/SKILL.md"
    mkdir -p "$dest"
    cp -R "$tmp/$name/skills/$name" "$dest/"
    echo "已安装 $name $tag"
  done
)
```

### 下载离线包

在能访问 GitHub 的电脑上按行下载，再把每行的两个文件放在各自的文件夹内带到目标电脑。**两个校验文件都叫 `SHA256SUMS`，请分开保存。**

| 技能 | 发行包 | 校验文件 |
| --- | --- | --- |
| 需求分析 | [product-requirements-v1.1.4.zip](https://github.com/wqliceman/product-requirements/releases/download/v1.1.4/product-requirements-v1.1.4.zip) | [SHA256SUMS](https://github.com/wqliceman/product-requirements/releases/download/v1.1.4/SHA256SUMS) |
| 代码评审 | [code-review-perf-v1.0.5.zip](https://github.com/wqliceman/code-review-perf/releases/download/v1.0.5/code-review-perf-v1.0.5.zip) | [SHA256SUMS](https://github.com/wqliceman/code-review-perf/releases/download/v1.0.5/SHA256SUMS) |

在 Windows 上进入对应文件夹，运行以下命令。每个文件夹内只放一个发行包和它的校验文件。升级时将最后一行改为 `& "$folder\install.ps1" -Update`。

```powershell
$zip = @(Get-ChildItem -File -Filter '*.zip')
if ($zip.Count -ne 1) { throw '请在只含一个发行包的文件夹内运行' }
$zip = $zip[0]
$line = Get-Content -LiteralPath .\SHA256SUMS | Where-Object { $_.EndsWith("  $($zip.Name)") }
if (!$line -or (Get-FileHash -LiteralPath $zip.FullName -Algorithm SHA256).Hash -ne ($line -split '\s+')[0]) {
    throw '校验失败，请检查技能名和版本'
}
$folder = Join-Path $PWD $zip.BaseName
if (Test-Path -LiteralPath $folder) { throw '解压目录已存在，请使用新目录' }
Expand-Archive -LiteralPath $zip.FullName -DestinationPath $folder -ErrorAction Stop
& "$folder\install.ps1"
```

### 手动复制

如果电脑不允许运行安装脚本，解压后把 `skills/` 下的整个技能文件夹复制到下表中的一个位置。保留内部的 `SKILL.md`、`agents/`、`references/` 等文件。不要把整个仓库放进扫描目录。

| 范围 | 放置技能文件夹的位置 |
| --- | --- |
| Windows 当前用户 | `%USERPROFILE%\.agents\skills` |
| macOS / Linux 当前用户 | `~/.agents/skills/` |
| 仅当前项目 | `<项目根目录>/.agents/skills/` |

例如用户级安装后的入口应是 `~/.agents/skills/product-requirements/SKILL.md` 或 `~/.agents/skills/code-review-perf/SKILL.md`。已有同名文件夹时先移出扫描目录备份。无需复制其他电脑的登录信息或整个 Codex 配置。详见 [Codex 技能目录说明](https://developers.openai.com/codex/skills/)。

## 验证安装

打开新对话输入 `$`，确认每个已装技能只出现一次。也可以直接粘贴下面的请求。列表未刷新时重新打开 Codex。

```text
只读检查 product-requirements 和 code-review-perf 的实际加载路径、是否重复和 SKILL.md 中的 metadata.version。
使用本页固定发行包时，期望版本分别为 1.1.4 和 1.0.5。使用源码时按各自的 metadata.version 核对。只装了一个就只核对该项，不安装、不更新、不修改文件。
```

先做一个不会修改工作区的检查。

```text
$code-review-perf 先只识别当前仓库、分支、提交和工作区改动，
说明本次快评会检查哪些内容。不要执行构建或修改文件。
```

将结果与 `git status --short --branch` 和 `git log -1 --oneline` 对照。仓库干净时如需评审某个模块，直接给出模块路径或名称。

## 使用示例

```text
$code-review-perf 只读复评最近两次提交，再按原计划判断本轮各阶段能否收尾。
按原编号列出修复证据、新回归、未交付内容和待验条件。别把未提交改动算进去。
```

把示例中的模块、版本、时间和编号换成自己的项目事实。说明对象、关注的后果、可执行的操作和希望获得的结论即可。

### 评审功能是否值得做

```text
$code-review-perf 有人建议给每个采集点增加“启动复位”开关。先看现有处理，
区分设备点和内存点，再对照适用的协议、Kepware 和 Ignition 的同类场景。
说明哪些已有证据，哪些仍是推断。对比维持现状、修改说明、增加配置的成本。
只分析，不写代码。
```

评审应说明实际使用者遇到了什么困难、谁负责提供或恢复值、是否存在误写风险，以及新增配置会增加哪些兼容和回归成本。若现有功能已满足需求，可以建议只改善提示。

### 诊断长期运行问题

```text
$code-review-perf 只读检查网关在下游断线后内存持续增长的问题。
沿采集、队列、重试、持久化和重连追踪，检查是否有积压上限和释放条件。
区分缓存高水位与持续泄漏，列出需要补采的指标。不连接现场，不重启、不压测。
```

### 判断性能改善是否可信

```text
$code-review-perf 对照两个版本的性能报告。检查缓存冷热、设备数量、采集周期、
请求次数和测量窗口是否一致。核实吞吐提高时是否出现漏采、延迟上升或补发积压。
证据不足时给出成本最低的验证方案。
```

### 复核发布条件

```text
$code-review-perf 只读复核候选版本的发布条件。按本仓库要求核对提交与制品、
配置兼容、升级回退、关键链路和回归证据。分别说明离线、隔离实机、正式现场
已验证的范围，给出放行建议及剩余条件。不发布、不部署。
```

### 限定范围实施整改

```text
$code-review-perf 仅修复上轮已确认的 PF-02 重复请求问题。
先记录请求次数和返回结果，再做最小改动并按相同条件复测。
保留既有刷新频率和接口契约，不增加全局缓存，不提交、不推送。
```

## 怎样读评审结论

**抓大放小。** 优先排查会导致停采、误写、丢数据或无法恢复的风险。严重性、证据强度和开发排期分别判断。轻微问题可以局部解决时，达到验收条件即停止扩大改动。

| 级别 | 含义 |
| --- | --- |
| P0 | 确认存在重大数据损坏、核心业务中断等严重后果 |
| P1 | 对核心功能、性能或可靠性有显著影响 |
| P2 | 特定条件下的局部问题 |
| P3 | 低影响建议 |

同一份报告中应区分已复现、源码确认、高概率风险、待验证假设和已排除。源码能解释一条可达路径，实际发生频率和性能收益仍需相应测量。评审意见本身不授权修改现场、提交代码或部署版本。

**何时查同类产品。** 新增通用功能、增减配置项、调整默认行为、优化价值不明或复杂度明显增加时，先查已有决策，再找同一场景下的可靠依据。注明来源、版本及限制。明确缺陷、既有规则回归和简单文案可直接处理。若限制联网，使用现有资料并标出缺口。

**触发调研后怎样报告。** 快评也要说清四件事。现场维持现状有什么后果？同类产品如何处理，依据在哪？最小改动对长稳和维护有何影响？最终建议是什么，理由是什么？可以合并为一小段。已有对照仍适用时直接引用，资料不足时说明缺口和核实方法。

例如，既定规则要求重启后保留同源采样，但测试证实采样丢失。修复丢失并补回归有直接依据。若同时提议新增三种启动策略，应单独说明现场需求和配置兼容代价。没有证据表明现有策略无法满足需求时，可先维持原选项，等有具体工况再评估。缺少同类产品资料不影响对已证实缺陷的处置。

**如何作取舍。** 可以维持现状、简化功能、改善体验、实施必要功能或暂缓。建议改动时要能说明验收条件，暂缓时保留风险和重评条件。避免把竞品差异直接记成缺陷。

### 技能内容

| 入口 | 用途 |
| --- | --- |
| [SKILL.md](skills/code-review-perf/SKILL.md) · [界面配置](skills/code-review-perf/agents/openai.yaml) | 工作方式、默认权限与中英文入口 |
| [综合清单](skills/code-review-perf/references/review-checklist.md) · [长稳](skills/code-review-perf/references/stability.md) · [性能对照](skills/code-review-perf/references/performance.md) · [发布复核](skills/code-review-perf/references/release.md) | 按实际问题选取检查范围 |
| [Go](skills/code-review-perf/references/go.md) · [.NET](skills/code-review-perf/references/dotnet.md) · [前端](skills/code-review-perf/references/frontend.md) | 技术栈专项 |
| [评审报告](skills/code-review-perf/assets/review-report.md) · [整改台账](skills/code-review-perf/assets/remediation-ledger.md) · [性能比较](skills/code-review-perf/assets/performance-comparison.md) | 需要落盘时可裁剪的模板 |
| [评审场景](skills/code-review-perf/evals/review-scenarios.json) | 21 个输入与预期检查点，供维护者核对技能行为 |

## 升级和回退

[安装脚本](install.ps1) 首次安装到 `~/.agents/skills/code-review-perf`，升级时也识别 `$CODEX_HOME/skills`（默认 `~/.codex/skills`）。项目安装或链接目录请按原方式维护。升级时沿用原安装位置和调用名。更新后查看安装目录中的 `SKILL.md`，确认 `metadata.version` 与所选版本一致。已安装的电脑无需重复新装。

**Windows 离线更新。** 下载目标版本，按[离线包说明](#下载离线包)核验并解压到新目录。从该目录运行下面的命令。请先查看本地自定义修改，更新会替换整个技能目录。

```powershell
.\install.ps1 -Update
```

脚本会显示旧版备份路径。备份位于原技能根目录旁的 `skill-backups` 中，与新装技能分开。要回退，可用上一版安装包再次运行更新命令。要恢复个人修改，先将当前版本移出扫描目录，再把备份目录以 `code-review-perf` 的名称放回原位置。

**Git 同步。** 要用 Git 管理 Windows 本地安装源时，首次检出指定版本。请将仓库检出到开发目录，避免把整个仓库放入技能目录。

```powershell
git clone https://github.com/wqliceman/code-review-perf.git
Set-Location code-review-perf
git switch --detach v1.0.5
.\install.ps1
```

后续在这个仓库运行 `git fetch --tags`，用 `git switch --detach <目标标签>` 切换版本，再执行 `.\install.ps1 -Update` 或按手动安装步骤更新。检出与安装相互独立，更新 Git 仓库后需要同步安装目录。

## 团队分发

当 `main` 上的 `skills/code-review-perf/SKILL.md` 中 `metadata.version` 递增时，[发布工作流](.github/workflows/release.yml)会创建对应的 `vX.Y.Z` 标签和 [GitHub Release](https://github.com/wqliceman/code-review-perf/releases/latest)，附原有带版本号的离线包、通用包、WorkBuddy 专用包和 `SHA256SUMS`。同版本跳过，降级或标签指向其他提交时停止。本页的双技能安装示例固定到已核验的版本，后续可从 Release 选择新版。

1. 维护者先核对技能中的 `metadata.version`、Git 标签及发布说明。选择一个稳定版本，保留同批 ZIP 和 SHA256SUMS。
2. 工程师可以直接从 [Releases](https://github.com/wqliceman/code-review-perf/releases) 下载。离线环境可在授权范围内分发这两个文件，无需复制个人 Codex 配置和登录信息。
3. 复核重要结论时，记录**技能版本**和**被评审项目的提交号**，必要时附上对应的测试环境。两者独立发布。

## 常见问题

| 现象 | 处理办法 |
| --- | --- |
| 仓库或版本页显示 404 | 确认仓库地址、版本标签和访问权限，或向维护者获取离线包 |
| PowerShell 拒绝执行脚本 | 遵循所在组织的执行策略，改用手动复制整个技能文件夹的方式 |
| 找不到入口 | 核对目录层级，确保 `code-review-perf/SKILL.md` 存在。重新打开 Codex，并核对当前项目的技能配置 |
| 出现两个同名入口 | 检查个人目录、旧版安装目录和项目目录，比较内容后将多余副本移到扫描目录外备份 |
| 需要卸载 | 将已安装的 `code-review-perf` 文件夹移出技能扫描目录，保留需要的个人修改与报告 |
| 没有性能数据或无法联网 | 先做源码评审，列出不能确认的内容和最小验证方案。不要把推测当作实测结论 |
