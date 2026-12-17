---
description: Explain anything (a question, topic, file, folder, diff, commit, branch or work item) for PMs, stakeholders and non-technical leaders, in simple words that keep the correct technical terms, concise and to the point. Answers in chat only.
argument-hint: "<question, topic, path, commit, branch or work item folder>"
disable-model-invocation: true
metadata:
  model-tier: Mid
---

# Explain

Explain what `$ARGUMENTS` names to a reader who is not technical but must understand it well enough to act.

Answers in chat only: changes no file, and runs no command but read-only git. Follow the replies rule in `.claude/rules/harness/replies.md` and the never-assume rule in `.claude/rules/harness/never-assume.md`.

## Step 1: Find what to explain

1. If `$ARGUMENTS` is empty, or it is unclear what it names or which part to explain, ask.
2. Read what it names: the files or folder, the uncommitted diff, the commit, the branch's changes against its base, or the work item folder's documents.
3. For a question about the project, find the facts in the codebase first. A fact the codebase does not settle is asked about or stated as unknown, never guessed.

## Step 2: Write the explanation

- **Answer first.** The first sentence is the whole answer as a complete claim, not a topic.
- **Impact before mechanism.** Lead with what changes for the reader: what they can now do, what risk is gone, what decision it enables. Explain how it works only when their next decision depends on it.
- **Keep the term, define it.** Use the correct technical term and define it in a plain clause the first time it appears. Never swap it for a vague stand-in; an undefined term is a defect.
- **One term, one meaning.** Once a term is chosen for a thing, use it every time.
- **Exact, not vague.** Numbers over adjectives. Code, commands, paths, identifiers and numbers stay exact. A condition stays as narrow as it is ("on Android only" never becomes "on mobile").
- **Short, active sentences.** Put the condition before the instruction.
- **Analogy only when it helps.** Anchor to something familiar, then say where the analogy breaks.
- **Gist, then at most three points.** Say if one point carries most weight. Go deeper only on request.
- **Simple, not wrong.** If simplifying hides a real risk, cost or limit, state it.
- **End with the action.** The last line says what the reader can now do or decide.

## Step 3: Check before sending

Reread the draft against Step 2: every term defined on first use, answer in the first sentence, every number and identifier exact, nothing simplified into something false, no preamble, recap or padding. Fix what fails, then send.
