# prompt-and-pray

A fused engineering skills plugin for **Antigravity (`agy`)** and **Claude Code**, combining the execution discipline of [obra/superpowers](https://github.com/obra/superpowers) with the architecture, domain modeling, and pragmatic feedback-loop techniques from [mattpocock/skills](https://github.com/mattpocock/skills).

Includes an automatic `SessionStart` bootstrap (`using-prompt-and-pray`) and an upstream update checker (`sync-upstream`) that alerts you when either upstream repository has new commits and asks before merging.

## Installation

### Antigravity (`agy`)

Clone directly into your global plugins directory:

```bash
git clone https://github.com/Elmira-Athena/prompt-and-pray.git ~/.gemini/config/plugins/prompt-and-pray
```

If you previously had the original `superpowers` plugin enabled, disable it to avoid duplicate skills and hooks:

```bash
agy plugin disable superpowers
```

### Claude Code

Install via the built-in plugin marketplace:

```bash
claude plugin marketplace add Elmira-Athena/prompt-and-pray
claude plugin install prompt-and-pray@prompt-and-pray
```

Or load a local clone directly for a session:

```bash
git clone https://github.com/Elmira-Athena/prompt-and-pray.git
claude --plugin-dir ./prompt-and-pray
```

*(If you also have the original `superpowers` plugin installed in Claude Code, disable it to prevent duplicate triggers.)*

## What's Inside (23 Skills)

### Upgraded Superpowers Skills (6 fused)
- **`brainstorming`** — Adds *Design-Tree Grilling* frontier rounds (`❓ Q1 ... ➡️ recommended answer`), fact-vs-decision separation, and inline links to `prototype` and `domain-modeling`.
- **`test-driven-development`** — Adds *Seams & Vertical Tracer-Bullet Slices*, 4 test anti-patterns (*Implementation-coupled, Tautological, Mock drift, Horizontal slicing*), plus `references/tests.md` and `references/mocking.md`.
- **`systematic-debugging`** — Adds *Secret Redaction*, *Build & Tighten a Red-Capable Feedback Loop* (10 loop patterns + `scripts/hitl-loop.template.sh`), *Minimise Repro*, *3–5 Ranked Falsifiable Hypotheses*, `[DEBUG-xxxx]` log tagging, and a *Perf* branch.
- **`requesting-code-review`** — Adds *Two-Axis Parallel Review* (two fresh subagents: **Standards** with 12 Fowler smells baseline + **Spec** compliance, reported side-by-side without cross-axis reranking).
- **`finishing-a-development-branch`** — Adds the structured *PR Body* format (`Summary` visual + `Evidence` Before/After + `Merge Danger` one-way/two-way door & blast radius).
- **`writing-skills`** — Adds *Writing for Agents* levers (Context pointers, Two loads, Leading words, Completion criteria, No-ops pruning) plus `references/writing-for-agents.md`.

### New Engineering & Workflow Skills (8)
- **`domain-modeling`** — Actively build and sharpen `GLOSSARY.md` (ubiquitous language) and load-bearing `docs/adr/`.
- **`codebase-design`** — Deep-module vocabulary (*Module, Interface, Depth, Seam, Adapter, Leverage, Locality*), deletion test, and *Design-it-twice* parallel exploration.
- **`improve-codebase-architecture`** — Scan git hotspots for shallow modules, render a visual Before/After HTML report, and grill through the chosen refactor.
- **`prototype`** — Throwaway prototypes: single-file HTML for logic/state validation, or toggleable UI variations on one route.
- **`handoff`** — Compact the current session into a clean handoff doc in `$TMPDIR` with timestamp, artifact pointers, and secret redaction.
- **`retro`** — Session retrospective targeting the agent environment (`AGENTS.md`, `CODING_STANDARDS.md`, automated guardrails, navigation pointers, tool economy, no-ops).
- **`security-audit`** — Evidence-first pre-ship security review (OWASP, AuthN/AuthZ/IDOR, Injection, XSS/CSRF/CORS, SSRF, secrets, file uploads, and dependency CVEs).
- **`sync-upstream`** — Checks `obra/superpowers` and `mattpocock/skills` against `upstream-state.json`, summarizes changes, and merges approved updates while preserving fusions.

### Core Superpowers Workflow Skills (9)
- **`using-prompt-and-pray`** *(auto-injected on `SessionStart`)*
- **`writing-plans`**, **`executing-plans`**, **`subagent-driven-development`**, **`dispatching-parallel-agents`**
- **`using-git-worktrees`**, **`verification-before-completion`**, **`receiving-code-review`**, **`diagnosing-superpowers`**

## Automatic Upstream Checks

On every `SessionStart`, the plugin hook runs `skills/sync-upstream/scripts/check-updates.sh --hook` (fast `git ls-remote`, 3–4s timeout, silent when offline or up to date). When new commits appear in `obra/superpowers` or `mattpocock/skills`, the agent invokes `sync-upstream`, shows what changed, and asks for your approval before modifying any files.

## Credits & License

Built on top of:
- [obra/superpowers](https://github.com/obra/superpowers) by Jesse Vincent (MIT)
- [mattpocock/skills](https://github.com/mattpocock/skills) by Matt Pocock (MIT)

Licensed under the [MIT License](LICENSE).
