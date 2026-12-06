<div align="center">

**简体中文** · [English](README.md)

<img src="assets/logo.svg" alt="agy-human logo" width="80" />

# agy-human

**Google Antigravity 零依赖轻量插件：实时编程「说人话 + 证据优先反谄媚」表达规范 · 按需 `wait-what` 费曼拆解与 `pushback` 对抗评审技能 · 兼容 Claude Code / Cursor / Codex**

[![Clones](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/zou172866/repo-traffic-archive/main/badges/Antigravity-agy-human.json)](https://github.com/zou172866/repo-traffic-archive)

[一键安装](#如何安装) · [效果对比](#三种表达风格对比) · [`wait-what` 拆解技能](#按需技能wait-what-深度复述) · [`pushback` 挑刺技能](#按需技能pushback-反谄媚对抗评审) · [跨工具复用](#在-claude-code--cursor--codex-中复用)

</div>

---

## agy-human 是什么？

`agy-human` 是面向 **Google Antigravity 桌面端 / IDE** 的轻量纯文本插件（同时可直接复用到 **Claude Code**、**Cursor** 和 **Codex**）。

日常和 AI 写代码、排错时，回复经常走向两个极端：
1. **纯黑话堆砌**：满屏抽象名词和被动语态，看半天不知道到底改了什么、为什么会坏。
2. **过度大白话降智**：只给泛泛比喻，把文件路径、函数名、报错码、验证命令全吞掉，排错和 Code Review 根本没法落地。

`agy-human` 用精炼的纯 Markdown 规范把两边拉回甜点区：

- **常驻表达规范（[`rules/AGENTS.md`](rules/AGENTS.md)）**：插件开启即生效。小改动用 1～3 句直白短文收尾、不拖节奏；复杂任务按倒金字塔输出——先用 1～2 句人话点破结论，紧接着逐字保留精确路径、函数/类名、配置键、原始报错与实跑验证结果，同时内置**证据优先反谄媚规则**（禁捧哏与道歉循环、剥离用户立场独立核验、无新证据不滑跪改口、允许建议“不改”），绝不为简洁截断报错、失败测试或安全告警。
- **按需 `wait-what` 拆解技能（[`skills/wait-what/SKILL.md`](skills/wait-what/SKILL.md)）**：当你没听懂上一轮技术解释、卡在复杂源码或报错里，说一句“深度复述 / 说人话 / 费曼拆解 / `wait-what`”即触发——直呼实体名、禁复读自造黑话，按「一句话定位 → 人话拆解机制（含类比代码映射与失效边界）→ 技术锚点与按后果排序的避坑」三层讲透，一周后回看仍能直接看懂。
- **按需 `pushback` 挑刺技能（[`skills/pushback/SKILL.md`](skills/pushback/SKILL.md)）**：当你在架构选型、Code Review 或重构前说“挑刺 / 反对派评审 / 别客气直说 / `pushback` / 值不值得改”时触发——禁三明治夸奖法，先剥离用户倾向独立核查代码与成本，严格分层区分「已证实缺陷」与「未验证风险」，长对话下可选派只读子代理盲审，改动不划算时直接建议停手。
- **Claude Code 原生输出风格（[`output-styles/agy-human.md`](output-styles/agy-human.md)）**：与 `rules/AGENTS.md` 语义等价的原生 `/output-style` 文件，内置 `keep-coding-instructions: true` 与每轮 `turn-reminder` 防遗忘及反谄媚护栏。

> **零外部运行时依赖**：不需要 Node.js，不需要 Python，不注册后台 Hook，也绝不修改 `~/.gemini/config/config.json`。

---

## 如何安装

在终端运行对应系统的一行命令，完成后 **重启或刷新 Antigravity 窗口** 即可生效。

**Windows（PowerShell 一行直装）：**

```powershell
irm https://raw.githubusercontent.com/zou172866/Antigravity-agy-human/main/install.ps1 | iex
```

**macOS / Linux（一行直装）：**

```bash
curl -fsSL https://raw.githubusercontent.com/zou172866/Antigravity-agy-human/main/install.sh | sh
```

**手动 `git clone` 安装：**

```powershell
# Windows (PowerShell)
git clone https://github.com/zou172866/Antigravity-agy-human.git "$HOME\.gemini\config\plugins\agy-human"
```

```bash
# macOS / Linux
git clone https://github.com/zou172866/Antigravity-agy-human.git "$HOME/.gemini/config/plugins/agy-human"
```

**仅安装技能（`wait-what` + `pushback`，跨工具通用）：**

```bash
npx -y skills add zou172866/Antigravity-agy-human
```

**一键卸载：**

```powershell
# Windows（本地仓库目录运行）
.\install.ps1 -Uninstall

# Windows（远程一行卸载）
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/zou172866/Antigravity-agy-human/main/install.ps1))) -Uninstall
```

```bash
# macOS / Linux（本地仓库目录运行）
sh ./install.sh --uninstall

# macOS / Linux（远程一行卸载）
curl -fsSL https://raw.githubusercontent.com/zou172866/Antigravity-agy-human/main/install.sh | sh -s -- --uninstall
```

---

## 三种表达风格对比

假设刚刚修复了一个经典前端 Bug：用户在搜索框快速打字时，旧搜索结果偶尔会覆盖最新结果。看看同一次修复的三种回复差别：

### 1. 纯黑话堆砌（一眼看不懂重点）
> “通过在检索编排 Hook 中引入与组件生命周期绑定的请求取消语义，修复了并发异步状态变更场景下由乱序响应回填引发的非确定性状态回退异常。”

*问题*：每个字都认识，合在一起要读两遍才知道改了什么；而且没有给出具体文件、函数名和验证证据。

### 2. 过度大白话降智（看着热闹，没法排错/Review）
> “其实就是你发了两个外卖订单，先点那单送得慢，后送到就把你新点的餐给顶掉了！我帮你把旧订单直接取消了，现在应该没问题啦！”

*问题*：把工程锚点删光了——不知道改了哪个文件、有没有吞掉正常的 `AbortError`、跑没跑过测试，也看不出真实系统里服务端请求是否真被终止。

### 3. `agy-human` 平衡版（第一眼看懂 + 100% 保留技术精度）
> **结论**：搜索框快速输入时不会再闪回旧结果——每次新输入都会先取消上一次未完成的请求。
>
> - **根因**：前一次慢请求比新请求晚返回，把 `results` 状态覆盖成了旧数据（**异步竞态 / Race Condition**）。
> - **改法与取舍**：在 `src/hooks/useSearch.ts` 的 `useSearch` 中为每次 `useEffect` 创建 `AbortController`，清理阶段调用 `controller.abort()`，并在 `catch` 中忽略 `err.name === "AbortError"`。未仅采用递增 `requestId` 丢弃旧响应，是因为主动取消还能省去无用的网络传输与 JSON 解析。
> - **验证结果**：运行 `npm test -- useSearch.test.ts`，4/4 通过（含乱序返回模拟用例）。
> - **边界说明**：依赖运行环境的 `fetch` 支持 `AbortSignal`；已发到后端的查询仍会执行完，除非服务端监听连接断开。

*效果*：3 秒抓住意图，同时具备完整的排错与 Code Review 溯源信息。

---

## 常驻规范：`rules/AGENTS.md`

安装并启用 `agy-human` 后，`rules/AGENTS.md` 自动生效，以轻量预算覆盖六条核心原则与防退化、反谄媚护栏：

1. **自适应详略与克制排版**：1～2 处小修或单点问答用 1～3 句直白短文收尾（结论 + 改动位置/命令 + 验证），标题/列表/表格仅承载真实结构、不作装饰；**绝不为简洁牺牲底线**，错误原文、失败测试输出、安全告警与破坏性操作确认必须完整保留。
2. **倒金字塔（先人话，后锚点）**：开头 1～2 句主动语态直说结果，禁寒暄捧哏（如“好问题”“完全正确”）与自夸反衬套话（如“我会做 X 而不是糟糕的 Y”）；下方逐字保留精确路径、符号名、配置键、原始错误码与实跑验证结果。
3. **先机制后术语，类比必映射**：不在专业精度上降智；关键机制首次出现时先用白话点透再括注术语；仅在确有帮助时打比方，且立即映射回真实代码对象。
4. **讲 Why 和取舍，不复读 Diff**：Diff 已经展示了改了哪行，回复聚焦根因与方案取舍；仅当隐含假设、限制或技术债会影响下一步决策或线上行为时才列出边界，不机械凑免责声明。
5. **证据优先，拒绝对话谄媚**：面对倾向性提问（如“这样做没问题吧 / X 是不是更好”）先剥离用户立场再独立核验；用户反问或质疑时，先看是否出现新证据——无新证据则坚持有据原判，确有误则 1 句直指错因并修正、禁道歉循环；前提有漏洞或改动收益低于风险时直接指出并允许建议“不改”，同时以事实与成本为准，防“杠精化”。
6. **过程短播报，收尾自包含**：多步任务里程碑一句白话同步进度，不刷屏长堆栈；终稿去试错流水账，收敛为「结论 → 根因与改法 → 验证结果 → 边界/下一步」。

> **冲突优先级**：与通用表达或排版提示冲突时优先遵循本规范，但不覆盖安全规则与各宿主工具自身的文件链接格式要求。

---

## 按需技能：`wait-what` 深度复述

当你觉得上一轮解释太绕、看源码卡壳，或想彻底搞懂一段复杂机制时，在对话框直接触发：

- `深度复述一下刚才的报错根因和调用链，并保留代码锚点`
- `没太听懂，用人话重讲一下这个状态机是怎么流转的，顺便说说最容易踩的坑`
- `用费曼拆解帮我理清 cache-analyzer.js 的命中判定逻辑`

### 三层阶梯输出结构与冷启动可读性

1. **一句话定位（上下文 + 结论）**：直呼具体文件、模块或机制名（禁用“它 / 这个逻辑 / 上述过程”等指代词），先补齐当前上下文再直出结论，确保一周后回看仍能一眼看懂。
2. **人话拆解机制（直觉层）**：借鉴 ASD-STE100 简明技术句法（一句一件事、主动语态、主语明确）按因果/时序讲清数据与控制流；对齐项目词表，**禁复读模型临时自造的抽象黑话**（一律还原为代码真实符号或用户原词）。若使用类比，强制补全：
   - **代码映射**：类比中的 A = 代码里的 `xxx`，B = `yyy`。
   - **类比边界**：明确指出类比在什么地方失效（并发、持久化、重试、内存语义等）。
3. **技术锚点与避坑（精度层）**：列出精确文件路径、核心符号分支与报错，说明设计权衡（Why & Trade-off）；**避坑按后果排序（重要 ≠ 有趣）**，只挑不理解就会踩雷（数据错乱、性能/额度暴涨、隐蔽回归）的关键点，不凑无关的命名或目录琐事。

> **严格边界隔离**：`wait-what` 仅用于编程、排错与源码架构理解，**不会**误触发到自媒体或营销文案改写场景。

---

## 按需技能：`pushback` 反谄媚对抗评审

当你在架构选型、PR 审查或动手重构前，想要不留情面但完全基于证据的独立评审，直接在对话框触发：

- `别客气直说问题，按 pushback 审一下当前方案的前提漏洞、硬伤和值不值得改`
- `用反对派评审帮我挑刺：这层缓存抽象到底值不值得加？`
- `反方审查一下这次重构 diff，看看是不是过度改动`

### 核心机制（先核验再表态 + 防杠精护栏）

1. **结论先行（Verdict）**：直接给出 `可行 / 有条件可行 / 不建议做 / 建议保持现状不改` 与 1 句直呼实体名的核心理由，禁用先夸再批的“三明治夸奖法”和道歉循环。
2. **输入去偏与 5 步核验**：先剥离提问者的倾向语气（*Ask Don't Tell*），对照真实代码、依赖版本与测试核查后再表态；同一会话连续讨论多轮、存在上下文附和惯性时，支持按宿主能力派发不带前文立场的只读子代理盲审。
3. **证据分层硬伤清单**：按后果严重度排序，严格区分 `[已证实缺陷]`（附文件/符号/复现条件）与 `[未验证风险]`（附最小验证步骤），主观代码风格默认省略不凑数。
4. **基线对比与可证伪条件**：拿当前提案与「保持现状 / 最简实现」对比收益与维护成本（不划算时明确建议停手），并说明哪项新证据会推翻本次判断。

> **防杠精化边界**：如果核验后方案确实成立或代码已足够干净，`pushback` 会直接确认或建议保持现状，绝不为了完成评审硬编不存在的缺陷。

---

## 在 Claude Code / Cursor / Codex 中复用

`agy-human` 采用开放的 Markdown 规则与 Agent Skills 结构，可零成本复用到其他 AI 编程工具：

| 工具 | 常驻规范 / 输出风格 | 按需技能（`skills/wait-what`、`skills/pushback`） |
| :--- | :--- | :--- |
| **Google Antigravity** | 一键安装脚本自动部署至 `~/.gemini/config/plugins/agy-human`（自动加载 `rules/AGENTS.md`） | 随插件自动启用 |
| **Claude Code** | **推荐原生 `/output-style`**：复制 `output-styles/agy-human.md` 至 `~/.claude/output-styles/` 或项目 `.claude/output-styles/`，启用 `/output-style agy-human` 获取每轮 `turn-reminder` 防遗忘能力；亦可将 `rules/AGENTS.md` 追加至 `~/.claude/CLAUDE.md` 或项目 `CLAUDE.md` | `npx -y skills add zou172866/Antigravity-agy-human` |
| **Cursor** | 复制 `rules/AGENTS.md` 为 `.cursor/rules/agy-human.mdc`（开启 `alwaysApply: true`） | `npx -y skills add zou172866/Antigravity-agy-human` |
| **OpenAI Codex** | 将 `rules/AGENTS.md` 追加至 `~/.codex/AGENTS.md` 或仓库 `AGENTS.md` | `npx -y skills add zou172866/Antigravity-agy-human` |

---

## 仓库目录结构

```text
Antigravity-agy-human/
├── plugin.json                 # Antigravity 官方插件清单
├── rules/
│   └── AGENTS.md               # 常驻「通俗与技术精度平衡」表达规范
├── skills/
│   ├── wait-what/
│   │   └── SKILL.md            # 按需 wait-what / 费曼拆解技能
│   └── pushback/
│       └── SKILL.md            # 按需 pushback 反谄媚对抗评审技能
├── output-styles/
│   └── agy-human.md            # Claude Code 原生 /output-style 风格文件（含 turn-reminder）
├── assets/
│   └── logo.svg                # 128×128 透明底明暗高对比矢量图标
├── install.ps1                 # Windows 零依赖 PowerShell 安装/卸载脚本
├── install.sh                  # macOS / Linux 零依赖 POSIX Shell 安装/卸载脚本（纯 LF）
├── README.md                   # 英文文档
├── README.zh-CN.md             # 简体中文文档
├── LICENSE                     # MIT 开源协议
├── .gitignore
└── .gitattributes              # 强制 *.sh 使用 LF、*.ps1 使用 CRLF
```

---

## 致谢与方法论来源

本项目的表达框架融合并借鉴了以下优秀社区项目与工程写作规范：

- [`smixs/awesome-claude-output-styles`](https://github.com/smixs/awesome-claude-output-styles) — 输出风格模式与信息密度平衡实践
- [`mattpocock/skills`](https://github.com/mattpocock/skills) — `wait-what` 按需复述与重构理解工作流
- [`anthropics/claude-plugins-official` (`explanatory-output-style`)](https://github.com/anthropics/claude-plugins-official) — 编程过程中同步解释设计要点与 Why 的输出模式
- [`guicortei/feynman-technique`](https://github.com/guicortei/feynman-technique) — 结构化费曼拆解与防自欺误区检验思路
- [`JuliusBrussee/caveman`](https://github.com/JuliusBrussee/caveman) — 去除空洞废话、保留高密度技术干货的精炼理念
- **Claude Code `concise` / `you-should-know` 与 Codex `pragmatic` 表达工程实践** — 不为简洁牺牲报错与安全底线、冷启动自包含命名锚点、按后果排序避坑，以及去捧哏/去反衬套话的克制排版原则
- **开源社区与研究级反谄媚实践** — [`obra/superpowers`](https://github.com/obra/superpowers)（`receiving-code-review` 先核验再表态流程）、[`huxleyli15/frank`](https://github.com/huxleyli15/frank)（新证据抗滑坡协议）、[`0xcjl/anti-sycophancy`](https://github.com/0xcjl/anti-sycophancy)（*Ask Don't Tell*, `arXiv:2602.23971` 输入去偏）、*SPINE*（`arXiv:2609.09090` 多轮抗压）与 *Your Wish Is My Commit*（`arXiv:2610.36346` 抑制过度顺从重构）
- **ASD-STE100**（简明技术英语规范）— 一句一件事、主动语态、主语明确

---

## 开源协议

[MIT](LICENSE) © 2026 zou172866
