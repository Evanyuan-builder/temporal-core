# temporal-core

> **Make Claude Code agents feel time pass.**
> Research-backed temporal awareness via lightweight hooks + skill — 0 dependencies, 0 config, 5-second install.

[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)
[![Status](https://img.shields.io/badge/status-v0.1%20probe-orange.svg)]()
[![Skill Standard](https://img.shields.io/badge/SKILL.md-compliant-green.svg)](https://agentskills.io)

## Why this exists

LLM agents systematically fail under real-time deadlines because they do not natively represent elapsed time. **Aher et al. (2026)**, *Real-Time Deadlines Reveal Temporal Awareness Failures in LLM Strategic Dialogues*, found that explicitly surfacing remaining time boosted negotiation acceptance odds **6×** — without changing the underlying model.

`temporal-core` is the minimal implementation of that idea for Claude Code: three small hooks inject elapsed-time signals into the agent's context, and a skill teaches the agent how to reason with them.

## What you get

When installed, your Claude Code session sees fragments like this in context:

```
[temporal-core] session elapsed: 12m 34s
[temporal-core] since last action: 47s
```

That's it. No new tools. No config. No daemon. The agent now has a wristwatch.

The bundled `temporal-awareness` skill teaches the agent how to use the signals — pacing decisions, deadline-aware prioritization, recency reasoning, honest "how long did this take" answers.

## Install

In Claude Code:

```
/plugin marketplace add Evanyuan-builder/temporal-core
/plugin install temporal-core@temporal-core
```

Or clone manually:

```bash
git clone https://github.com/Evanyuan-builder/temporal-core \
  ~/.claude/plugins/temporal-core
```

**Requires** `jq` on PATH (`brew install jq` on macOS). If missing, hooks gracefully no-op rather than break your session.

## How it works

```
┌─────────────────────────────────────────────────┐
│ User submits prompt                             │
│   ↓                                             │
│ UserPromptSubmit hook                           │
│   → reads session-start timestamp               │
│   → computes elapsed                            │
│   → injects [temporal-core] session elapsed: …  │
│                                                 │
│ Agent sees the signal.                          │
│ The bundled skill teaches it what to do.        │
│                                                 │
│ Agent decides to use a tool                     │
│   ↓                                             │
│ PreToolUse hook                                 │
│   → reads last-action timestamp                 │
│   → injects [temporal-core] since last action: … │
└─────────────────────────────────────────────────┘
```

State lives in `${TMPDIR}/temporal-core/${SESSION_ID}/` — two files, both epoch seconds. No persistence beyond the session.

## v0.1 scope

**Does**:
- Per-session elapsed time at every user turn
- Inter-action gap before every tool call
- Auto-suppress noisy < 5s gaps
- Graceful no-op if `jq` unavailable

**Does not (yet)**:
- Track time across sessions
- Enforce or alert on deadlines
- Integrate with memory recency weighting
- Track wall-clock time of long-running tools

## Roadmap

- **v0.1** — single-session elapsed signals (this release)
- **v0.2** — Memory Core integration (recency weighting), cross-session continuity, deadline-aware skills
- **v0.3** — MCP server form for cross-client use (Cursor, Codex CLI, Continue)
- **v1.0** — Stable API, plugin marketplace publish, full eval against Aher et al. methodology

## Research basis

- Aher et al., *Real-Time Deadlines Reveal Temporal Awareness Failures in LLM Strategic Dialogues* (2026) — [arxiv.org/html/2601.13206v1](https://arxiv.org/html/2601.13206v1)
- Cognee, *Temporal Cognification: Time-Aware AI Memory for LLMs* — [cognee.ai/blog](https://www.cognee.ai/blog/cognee-news/unlock-your-llm-s-time-awareness-introducing-temporal-cognification)
- Test of Time benchmark (2024) — [arxiv.org/html/2406.09170v1](https://arxiv.org/html/2406.09170v1)
- TIME multi-level benchmark (2026) — [huggingface.co/papers/2505.12891](https://huggingface.co/papers/2505.12891)

## Contributing

Issues and PRs welcome. v0.1 is a probe — if you find the signals useful, tell us how; if you don't, tell us why. Both move v0.2 in the right direction.

## License

Apache-2.0 © 2026 Li Xiaohan (Evan Yuan)

Built as part of the Industrial OS substrate stack — alongside [Memory Core](https://github.com/Evanyuan-builder/memory-core), [RoleCore](https://github.com/Evanyuan-builder/rolecore), and [EvanCore](https://github.com/Evanyuan-builder/evancore).
