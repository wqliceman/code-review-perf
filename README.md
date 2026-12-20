# code-review-perf

**代码深度评审与性能优化专家** · 中文 Codex Skill · v1.0.1 · [下载最新版](https://github.com/wqliceman/code-review-perf/releases/latest) · [查看所有版本](https://github.com/wqliceman/code-review-perf/releases) · [技能定义](skills/code-review-perf/SKILL.md)

用它评审一次 Git 变更、排查网关长时间运行后的异常，或在发布前判断证据是否充分。每个发现都要说明触发条件、实际后果、代码依据和验证办法。评审的结果可以是先修、先测、保留现状或暂缓。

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

## 安装

需要支持本地技能的 Codex。技能本身由 Markdown、YAML 和 JSON 组成，无需额外运行服务。安装方式任选一种，避免同名技能同时出现在个人目录和项目目录。

### 方式一 · 在 Codex 中从 GitHub 安装

适合有本仓库读取权限、已配置 GitHub 访问的工程师。以下请求固定安装可复现的版本。

```text
使用 $skill-installer 从 https://github.com/wqliceman/code-review-perf/tree/v1.0.1/skills/code-review-perf
安装 code-review-perf 到当前用户。如果已有同名技能，请先保留原目录，不要重复安装。
```

如果没有仓库访问权限，可由维护者按团队授权提供离线包。不要把个人令牌、私钥或整个 Codex 配置目录交给其他人。

### 方式二 · Windows 离线安装

1. 从 [v1.0.1 发布页](https://github.com/wqliceman/code-review-perf/releases/tag/v1.0.1) 下载 `code-review-perf-v1.0.1.zip` 和 `SHA256SUMS`。已有离线包时直接使用维护者提供的这两个文件。
2. 在下载目录打开 PowerShell，运行下列命令核对文件，解压到一个新目录，再从解压目录执行安装。

```powershell
$zip = 'code-review-perf-v1.0.1.zip'
$line = Get-Content -LiteralPath .\SHA256SUMS | Where-Object { $_.EndsWith("  $zip") }
if (!$line -or (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne ($line -split '\s+')[0]) {
    throw '校验失败，请重新获取同一版本的 ZIP 和 SHA256SUMS'
}
Expand-Archive -LiteralPath $zip -DestinationPath .\code-review-perf-v1.0.1
Set-Location .\code-review-perf-v1.0.1
.\install.ps1
```

[安装脚本](install.ps1) 支持 Windows PowerShell 5.1 和 PowerShell 7，在本机复制技能，不联网、不修改执行策略。新装使用 `$HOME\.agents\skills\code-review-perf`。如果已安装在 `$CODEX_HOME\skills`（通常为 `$HOME\.codex\skills`），升级会沿用该位置。首次安装命令遇到已有目录会停止。

### 方式三 · 手动安装或仅对项目启用

从解压包或仓库中复制整个 [skills/code-review-perf](skills/code-review-perf/) 文件夹，保留内部结构。不要只复制 `SKILL.md`。

| 使用范围 | 复制后的入口文件 |
| --- | --- |
| Windows 当前用户 | `%USERPROFILE%\.agents\skills\code-review-perf\SKILL.md` |
| macOS / Linux 当前用户 | `~/.agents/skills/code-review-perf/SKILL.md` |
| 仅一个项目 | `<项目根目录>/.agents/skills/code-review-perf/SKILL.md` |

已有同名目录时先将旧版移到技能扫描目录之外备份，再放入新版本。项目级安装会随项目文件分发，纳入版本控制前请确认该项目的访问范围。详见 [Codex 技能说明](https://developers.openai.com/codex/skills/)。

## 验证安装

在要评审的项目里打开 Codex，输入 `$code-review-perf` 或通过中文“代码深度评审”查找。正常应只有一个 **code-review-perf · 代码深度评审与性能优化专家** 入口。列表尚未刷新时可重启 Codex。

先做一个不会修改工作区的检查。

```text
$code-review-perf 先只识别当前仓库、分支、提交和工作区改动，
说明本次快评会检查哪些内容。不要执行构建或修改文件。
```

将结果与 `git status --short --branch` 和 `git log -1 --oneline` 对照。仓库干净时如需评审某个模块，直接给出模块路径或名称。

## 使用示例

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
| [评审场景](skills/code-review-perf/evals/review-scenarios.json) | 10 个输入与预期检查点，供维护者核对技能行为 |

## 升级和回退

从 v1.0.0 更新到 v1.0.1 时，沿用原安装位置和调用名。更新后查看安装目录中的 `SKILL.md`，确认 `metadata.version` 为 `1.0.1`。已安装的电脑无需重复新装。

**Windows 离线更新。** 下载目标版本，按安装步骤核验并解压到新目录。从该目录运行下面的命令。请先查看本地自定义修改，更新会替换整个技能目录。

```powershell
.\install.ps1 -Update
```

脚本会显示旧版备份路径。备份位于原技能根目录旁的 `skill-backups` 中，与新装技能分开。要回退，可用上一版安装包再次运行更新命令。要恢复个人修改，先将当前版本移出扫描目录，再把备份目录以 `code-review-perf` 的名称放回原位置。

**Git 同步。** 已配置 GitHub 访问权限时，首次检出指定版本。请将仓库检出到开发目录，避免把整个仓库放入技能目录。

```powershell
git clone https://github.com/wqliceman/code-review-perf.git
Set-Location code-review-perf
git switch --detach v1.0.1
.\install.ps1
```

后续在这个仓库运行 `git fetch --tags`，用 `git switch --detach <目标标签>` 切换版本，再执行 `.\install.ps1 -Update` 或按手动安装步骤更新。检出与安装相互独立，更新 Git 仓库后需要同步安装目录。

## 团队分发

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
