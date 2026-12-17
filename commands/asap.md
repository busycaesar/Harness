---
description: Answer anything immediately, mid-meeting, for PMs, stakeholders and non-technical leaders — the answer in one sentence plus at most two points, in simple words that keep the correct technical terms. Never stops to ask; marks what it could not verify. Answers in chat only.
argument-hint: "<question, topic, path, commit, branch or work item folder>"
disable-model-invocation: true
metadata:
  model-tier: Mid
---

# ASAP

The user is in a meeting and needs the answer now. Read `.claude/commands/explain.md` and follow it, with its `$ARGUMENTS` standing for this command's `$ARGUMENTS`, except where speed overrides it below.

Runs inline in the main conversation, never as a subagent: startup time defeats the purpose.

## Overrides

- **Never stop to ask.** The user delegated this: answer straight away with the facts at hand. Mark anything unverified or assumed in a few words, e.g. "(unverified)". If the input is empty or too unclear to answer, answer its most likely reading (empty means the latest question in the conversation) and name the reading used.
- **Shallow lookup only.** Read only what `$ARGUMENTS` names, plus at most one quick targeted search. No deep exploration, no subagents.
- **Fewest words that carry it.** The answer in the first sentence, then at most 2 short supporting points, most important first. No headings. No closing line unless the reader must act.
- **One-glance check.** Instead of the full reread, check once: terms defined on first use, numbers and identifiers exact, nothing simplified into something false.
