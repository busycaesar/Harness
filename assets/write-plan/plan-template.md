# Plan: {Title}

Requirements: {path to the requirements file, or "inline" when they were given in the conversation}

## Source requirements

{Only when the requirements were given inline: paste them verbatim. Omit this section when they come from a file.}

## Requirements covered

- R1 — {one-line summary}
- R2 — {one-line summary}

## Codebase context

- {Relevant module, pattern or convention, and why it matters.} (`path/to/file.ext:line`)

Project commands:

- Build: `{command}` | none recorded
- Lint / type check: `{command}` | none recorded

## Decisions

- D1 — {Technical decision}. Why: {reason}. Decided by: {agent, following `path:line` | user}.

## Signature impact

{One row per existing public unit whose signature changes; "None" when none does.}

| Unit     | Old signature | New signature | Callers                    |
| -------- | ------------- | ------------- | -------------------------- |
| `{name}` | `{old}`       | `{new}`       | `path:line` (T#), …        |

## Waves

```mermaid
flowchart LR
  subgraph W1[Wave 1]
    T1[T1 · {short title}]
  end
  subgraph W2[Wave 2]
    T2[T2 · {short title}]
    T3[T3 · {short title}]
  end
  T1 --> T2
  T1 --> T3
```

| Wave | Tasks  | Runs after |
| ---- | ------ | ---------- |
| 1    | T1     | —          |
| 2    | T2, T3 | Wave 1     |

## Tasks

### T1 — {short title}

- Wave: 1
- Covers: R1, R2
- Files: `path/a.ext` (create), `path/b.ext` (modify)
- Units:
  - `{name}({params}) -> {result}` — {one-sentence responsibility}
- Depends on: —
- Approach: {what to change and how, in a few lines; name the pattern to follow}
- Done when: {checkable condition and the recorded command or inspection that proves it}

### T2 — {short title}

...

## Red-team

{Skipped: not a risky change | Signed off in round {n} | Rounds run: 2, holes left below}

- H1 — {hole} (`path:line`). Blocks: yes | no. Done: {the fix, the user's answer, or "recorded"}.
