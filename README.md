<div align="center">

[简体中文](README.zh-CN.md) · **English**

<img src="assets/logo.svg" alt="agy-human logo" width="80" />

# agy-human

**Google Antigravity plugin: speak human with evidence-first anti-sycophancy · on-demand `wait-what` Feynman breakdown & `pushback` adversarial review · zero Node/Python dependencies**

[![Clones](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/zou172866/repo-traffic-archive/main/badges/Antigravity-agy-human.json)](https://github.com/zou172866/repo-traffic-archive)

[How to Install](#how-to-install) · [Comparison](#before-vs-after-comparison) · [`wait-what` Skill](#on-demand-wait-what-skill) · [`pushback` Skill](#on-demand-pushback-skill) · [Cross-Tool Reuse](#use-with-claude-code-cursor--codex)

</div>

---

## What is agy-human?

`agy-human` is a lightweight, zero-dependency plugin for **Google Antigravity Desktop / IDE** (and directly reusable in **Claude Code**, **Cursor**, and **Codex**).

AI coding assistants often fall into one of two traps:
1. **Wall of jargon** — passive-voice essays packed with abstractions that hide what actually changed or broke.
2. **Dumbed-down hand-waving** — overly casual metaphors that omit file paths, symbols, error codes, and verification commands, leaving you with nothing usable for debugging or code review.

`agy-human` solves both with compact, pure-Markdown prompt components:

- **Always-on Rule ([`rules/AGENTS.md`](rules/AGENTS.md))**: Keeps every coding turn immediately readable at a glance (1–3 plain sentences for small fixes; inverted-pyramid headline first, mechanism before jargon, Why & trade-offs over diff narration, evidence-first anti-sycophancy, actionable caveats only) while preserving exact paths, symbols, parameters, raw errors, failing test outputs, security warnings, and destructive-action confirmations verbatim.
- **On-demand `wait-what` Skill ([`skills/wait-what/SKILL.md`](skills/wait-what/SKILL.md))**: Activates whenever you say *"深度复述"*, *"wait-what"*, *"explain in plain language"*, *"说人话"*, or *"费曼拆解"* during debugging or reading complex code — using self-contained entity names, zero invented jargon, explicit analogy-to-code mappings & failure boundaries, and consequence-ranked pitfalls so it stays clear even a week later.
- **On-demand `pushback` Skill ([`skills/pushback/SKILL.md`](skills/pushback/SKILL.md))**: Activates when you ask for blunt architecture/code critique (*"挑刺"*, *"反对派评审"*, *"别客气直说"*, *"pushback"*, *"red-team"*, *"值不值得改"*) — stripping user framing (*Ask Don't Tell*), verifying against real code before taking a stance, separating confirmed defects from unverified risks, optionally running blind read-only subagent review in long threads, and recommending leaving code untouched when churn outweighs benefit.
- **Claude Code Native Output Style ([`output-styles/agy-human.md`](output-styles/agy-human.md))**: Semantically equivalent native `/output-style` file with `keep-coding-instructions: true` and a per-turn `turn-reminder` anti-drift & anti-sycophancy guardrail.

> **Zero external runtime**: Pure Markdown + SVG + native shell installers. No Node.js, no Python, no background hooks, and never edits `~/.gemini/config/config.json`.
>
> **Language note**: `rules/AGENTS.md` and `skills/wait-what/SKILL.md` are crafted in Simplified Chinese (ideal for Chinese-speaking engineers working on multilingual/English codebases), while `output-styles/agy-human.md` ships in English for Claude Code's native `/output-style`. You can translate or customize any file freely after cloning.

---

## How to Install

Run the one-line installer for your OS, then **restart or reload your Antigravity window**.

**Windows (PowerShell):**

```powershell
irm https://raw.githubusercontent.com/zou172866/Antigravity-agy-human/main/install.ps1 | iex
```

**macOS / Linux:**

```bash
curl -fsSL https://raw.githubusercontent.com/zou172866/Antigravity-agy-human/main/install.sh | sh
```

**Manual `git clone` install:**

```bash
# macOS / Linux
git clone https://github.com/zou172866/Antigravity-agy-human.git "$HOME/.gemini/config/plugins/agy-human"
```

```powershell
# Windows (PowerShell)
git clone https://github.com/zou172866/Antigravity-agy-human.git "$HOME\.gemini\config\plugins\agy-human"
```

**Skills-only install (`wait-what` + `pushback`, cross-agent via `npx skills`):**

```bash
npx -y skills add zou172866/Antigravity-agy-human
```

**Uninstall:**

```powershell
# Windows (local clone)
.\install.ps1 -Uninstall

# Windows (remote one-liner)
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/zou172866/Antigravity-agy-human/main/install.ps1))) -Uninstall
```

```bash
# macOS / Linux (local clone)
sh ./install.sh --uninstall

# macOS / Linux (remote one-liner)
curl -fsSL https://raw.githubusercontent.com/zou172866/Antigravity-agy-human/main/install.sh | sh -s -- --uninstall
```

---

## Before vs. After Comparison

Suppose you just fixed a classic search-box bug where typing fast causes stale results to overwrite newer ones. Compare three ways an AI assistant explains the exact same fix:

### 1. Jargon Wall (Dense, buries the point)
> "A nondeterministic asynchronous state mutation anomaly was remediated via lifecycle-bound cancellation semantics within the search orchestration hook, eliminating out-of-order response reconciliation regressions across concurrent invocations."

*Problem*: Sounds smart, forces you to re-read twice just to learn what broke, and still hides the exact file, symbol, and verification result.

### 2. Over-simplified / Dumbed-Down (Friendly, useless for engineering)
> "Basically your two searches were racing each other like two delivery drivers, and the slower driver arrived last and swapped your food! I fixed it so the old delivery gets canceled. Everything looks good now!"

*Problem*: Cute analogy, zero engineering traceability. No file path, no symbol name, no error handling detail, no proof anything was tested, and the analogy hides real edge cases like `AbortError` handling.

### 3. `agy-human` Balanced (Plain headline + exact technical anchors)
> **Conclusion**: Typing quickly in the search box no longer flashes stale results — each new keystroke now cancels the previous in-flight request before issuing the next one.
>
> - **Root cause**: An earlier slower request returned after a newer request and overwrote `results` state (**asynchronous race condition**).
> - **Change & Why**: Added an `AbortController` per effect cycle in `src/hooks/useSearch.ts` (`useSearch`, `useEffect` cleanup calls `controller.abort()`), and ignored `err.name === "AbortError"` in `catch`. Chose request cancellation over a monotonically increasing `requestId` guard alone because it also saves redundant network/JSON parsing work.
> - **Verification**: `npm test -- useSearch.test.ts` → 4/4 passed (including out-of-order mock response resolution).
> - **Boundary / Caveat**: Assumes the underlying `fetch` polyfill honors `AbortSignal`; server-side queries already started still run to completion unless the API checks client disconnect.

*Result*: You grasp the change in 3 seconds **and** have every exact anchor needed for code review and future debugging.

---

## Always-On Rule: `rules/AGENTS.md`

While `agy-human` is enabled in Antigravity, `rules/AGENTS.md` is automatically loaded within a tight token budget, combining six disciplined principles with anti-degradation and anti-sycophancy guardrails:

1. **Adaptive Verbosity & Purposeful Formatting**: Small 1–2 file fixes or direct lookups get 1–3 plain sentences (`conclusion + location/command + verification`), using headings/lists/tables only for real structure rather than decoration. **Never trade accuracy or safety for brevity**: raw error text, failing test output, security warnings, and destructive-action confirmations are always preserved verbatim.
2. **Inverted Pyramid (Plain Conclusion → Technical Anchors)**: Lead with 1–2 short, active-voice sentences stating what changed or broke—skipping filler, sycophancy (e.g., *"Great question"*, *"You're absolutely right"*), and self-congratulatory contrast framing (e.g., *"I'll do X instead of sloppy Y"*). Immediately follow with verbatim file paths, symbols, config keys, error codes, and actual verification results.
3. **Mechanism Before Name & Grounded Analogies**: Keep real engineering terminology—explain what happens first in plain action words, then attach the accurate term. Any analogy must immediately map back to real code objects.
4. **Why & Trade-offs Over Diff Narration**: The diff already shows *what* lines changed; explain the root cause and why this design beat alternatives. List caveats, assumptions, or technical debt **only** when they affect the next decision or production behavior—no boilerplate disclaimers.
5. **Evidence-First & Anti-Sycophancy**: For leading prompts (e.g., *"Isn't X better?"*), strip user framing first and verify independently against code, docs, or tests. When challenged, require new verifiable evidence before reversing a supported stance; if actually wrong, state the root cause and fix in one line without apology loops. Call out flawed premises early, recommend leaving code untouched when churn outweighs benefit, and base both agreement and pushback on facts and cost (never performative contrarianism).
6. **Milestone Briefs & Self-Contained Closing**: During multi-step work, give crisp plain-language progress checkpoints without dumping raw stack traces; strip trial-and-error logs from the final reply (`Conclusion → Root Cause & Fix → Verification → Caveats / Next Step`).

> **Precedence**: When this rule conflicts with generic prose or formatting hints, follow it first—without overriding safety rules or host-specific file-link syntax requirements.

---

## On-Demand `wait-what` Skill

When an explanation still feels foggy — or you are stepping through unfamiliar architecture or a tangled stack trace — invoke `wait-what` naturally in chat:

- *"深度复述 / wait-what — explain that race condition again in plain words without dropping code anchors"*
- *"用人话把刚才那段状态流转重讲一遍，顺便说说最容易误解的点"*
- *"用费曼拆解帮我看懂 `store.js` 和 `cache-analyzer.js` 怎么协作"*

### How `wait-what` responds (3-Tier Ladder & Cold-Start Readability)

1. **One-Line Orientation (Context + Conclusion)**: Names concrete files, modules, or mechanisms directly (no vague pronouns like *"it"*, *"this logic"*, or *"the process above"*) so the summary remains self-contained even a week later.
2. **Plain Mechanism Breakdown (Intuition Layer)**: Walks causal/chronological data and control flow in short, active-voice sentences (inspired by ASD-STE100). Aligns with project terminology and **never repeats model-invented jargon**—translating abstract labels from prior turns back into real code symbols or the user's own terms. If an analogy helps, it strictly prints:
   - **Code Mapping**: Analogy A = `actualSymbolA`, B = `actualSymbolB`.
   - **Analogy Boundary**: Where the real system diverges (concurrency, persistence, retries, memory semantics).
3. **Technical Anchors & Pitfalls (Precision Layer)**: Exact file paths, symbols, key branches, and errors plus *Why & Trade-off*. **Pitfalls are ranked by consequence (*important ≠ interesting*)**—highlighting bugs that cause data corruption, performance/quota spikes, or silent regressions instead of trivial naming or folder details.

> **Scope guard**: `wait-what` is strictly scoped to programming, debugging, and source-code comprehension — it will **not** hijack marketing or social-media copywriting requests.

---

## On-Demand `pushback` Skill

When you want blunt, evidence-backed scrutiny of an architecture proposal, PR, or refactoring idea — without compliment sandwiches or rubber-stamping — invoke `pushback` naturally in chat:

- *"别客气直说问题，按 pushback 审一下当前方案的前提漏洞、硬伤和值不值得改"*
- *"Give me an adversarial pushback review on this caching layer — is it actually worth adding?"*
- *"用反方审查帮我看看这次重构有没有过度设计"*

### How `pushback` responds (Verification-First & Anti-Contrarian)

1. **Verdict First**: Opens directly with `Viable / Conditionally Viable / Not Recommended / Keep As-Is` and one concrete, entity-named reason — zero prefatory praise or apology loops.
2. **Input Debiasing & 5-Step Verification**: Strips user conviction first (*Ask Don't Tell*), extracts core premises, and verifies against actual repository code, dependency versions, and tests before responding. In long multi-turn threads where conversational inertia has built up, it can optionally delegate a blind read-only subagent review (passing only files, diff, and objective goals without prior opinion framing).
3. **Evidence-Tiered Findings**: Ranks issues by consequence and strictly separates `[Confirmed Defect]` (with file/symbol/repro proof) from `[Unverified Risk]` (with the minimal check needed), omitting nitpicky style preferences.
4. **Baseline Comparison & Falsifiability**: Compares the proposal against doing nothing / the simplest alternative (explicitly recommending *"do not change"* when code churn outweighs benefit), and states what new evidence would overturn the verdict.

> **Anti-contrarian guard**: If verification confirms the proposal is sound or the code is already clean, `pushback` says so plainly instead of inventing fake bugs to look critical.

---

## Use with Claude Code, Cursor & Codex

Because `agy-human` is pure Markdown following open agent standards, you can reuse its components across other coding agents:

| Tool | Always-On Rule / Output Style | On-Demand Skills (`skills/wait-what`, `skills/pushback`) |
| :--- | :--- | :--- |
| **Google Antigravity** | Automatic via one-line installer (`~/.gemini/config/plugins/agy-human`, loads `rules/AGENTS.md`) | Automatic via plugin |
| **Claude Code** | **Recommended native `/output-style`**: Copy `output-styles/agy-human.md` to `~/.claude/output-styles/` or `.claude/output-styles/`, then run `/output-style agy-human` for per-turn `turn-reminder` anti-drift; or append `rules/AGENTS.md` into `~/.claude/CLAUDE.md` / project `CLAUDE.md` | `npx -y skills add zou172866/Antigravity-agy-human` |
| **Cursor** | Copy `rules/AGENTS.md` into `.cursor/rules/agy-human.mdc` (`alwaysApply: true`) | `npx -y skills add zou172866/Antigravity-agy-human` |
| **OpenAI Codex** | Append `rules/AGENTS.md` into `~/.codex/AGENTS.md` or repo `AGENTS.md` | `npx -y skills add zou172866/Antigravity-agy-human` |

---

## Repository Structure

```text
Antigravity-agy-human/
├── plugin.json                 # Official Antigravity plugin manifest
├── rules/
│   └── AGENTS.md               # Always-on balanced coding communication rule
├── skills/
│   ├── wait-what/
│   │   └── SKILL.md            # On-demand wait-what / Feynman breakdown skill
│   └── pushback/
│       └── SKILL.md            # On-demand anti-sycophancy adversarial review skill
├── output-styles/
│   └── agy-human.md            # Native Claude Code /output-style (with turn-reminder)
├── assets/
│   └── logo.svg                # 128x128 transparent high-contrast vector icon
├── install.ps1                 # Zero-dependency Windows PowerShell installer/uninstaller
├── install.sh                  # Zero-dependency POSIX sh installer/uninstaller (LF)
├── README.md                   # English documentation
├── README.zh-CN.md             # Simplified Chinese documentation
├── LICENSE                     # MIT License
├── .gitignore
└── .gitattributes              # Enforces LF for *.sh and CRLF for *.ps1
```

---

## Credits & Inspiration

`agy-human` synthesizes practical ideas from open-source prompt engineering and technical writing communities:

- [`smixs/awesome-claude-output-styles`](https://github.com/smixs/awesome-claude-output-styles) — curated output style patterns balancing clarity and signal density
- [`mattpocock/skills`](https://github.com/mattpocock/skills) — the `wait-what` restatement workflow for re-explaining dense code concepts on demand
- [`anthropics/claude-plugins-official` (`explanatory-output-style`)](https://github.com/anthropics/claude-plugins-official) — surfacing concise design insights and *Why* alongside code edits
- [`guicortei/feynman-technique`](https://github.com/guicortei/feynman-technique) — structured Feynman breakdown and misconception checks
- [`JuliusBrussee/caveman`](https://github.com/JuliusBrussee/caveman) — stripping filler prose while keeping high-density technical substance
- **Claude Code `concise` / `you-should-know` & Codex `pragmatic` writing engineering patterns** — never sacrificing errors/safety for brevity, self-contained cold-start anchors, consequence-ranked pitfalls, and sycophancy-free purposeful formatting
- **Anti-sycophancy open-source & research foundations** — [`obra/superpowers`](https://github.com/obra/superpowers) (`receiving-code-review` verification-first protocol), [`huxleyli15/frank`](https://github.com/huxleyli15/frank) (evidence-bound pushback), [`0xcjl/anti-sycophancy`](https://github.com/0xcjl/anti-sycophancy) (*Ask Don't Tell*, `arXiv:2602.23971`), *SPINE* (`arXiv:2609.09090`, multi-turn flip-flop resistance), and *Your Wish Is My Commit* (`arXiv:2610.36346`, stopping over-compliant refactoring churn)
- **ASD-STE100** (Simplified Technical English) — one idea per sentence, active voice, and unambiguous actors

---

## License

[MIT](LICENSE) © 2026 zou172866
