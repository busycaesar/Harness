---
description: Score this repo's harness commands (commands/) and skills (skills/) against the locked rubric and save the scores as a JSON snapshot. Use to measure their quality before and after changes.
argument-hint: <output JSON path> [command or skill names…]
disable-model-invocation: true
metadata:
  model-tier: Frontier
---

# Score harness: score harness commands and skills

Score this repo's harness commands and skills with the rubric and write the results to the output path in `$ARGUMENTS`. A harness command's files are `commands/<name>.md` and its `assets/<name>/` folder, if any; a harness skill's are its `skills/<name>/` folder.

## Rules

- Never edit the rubric (`.claude/rubric.md`), `.claude/rules/skill-conventions.md`, or any command or skill. This command only reads and scores.
- Judges see only the rubric, the conventions and the files being scored: never earlier scores, research findings, or what changed.

## Step 1: Inputs

1. The first argument is the output path for the JSON snapshot. If none is given, use `.claude/benchmarks/<YYYY-MM-DD-HHMM>/scores.json`.
2. The remaining arguments are names. If none are given, score every `commands/<name>.md` and every folder in `skills/` that has a `SKILL.md`. If a named one does not exist, or a name is both a command and a skill, stop and say which.
3. Read the rubric from `.claude/rubric.md` and note its version from the `version` key in its frontmatter.
4. Read `judge_runs` from `.claude/config/improve-harness.yaml` (default: 1).

## Step 2: Judge each one

For each name, launch `judge_runs` judge subagents with the `Agent` tool, all in one message so they run in parallel. Give each judge:

- the full rubric file;
- the full `.claude/rules/skill-conventions.md`;
- every one of its files, in full, each with its path;
- this instruction: "Score this against the rubric. Quote evidence for every dimension. Return only the JSON in the rubric's 'Judge output' format."

Judges for different names may run in the same message.

## Step 3: Combine

For each name:

1. Parse each judge's JSON. If one is malformed, re-run that judge once; if it fails again, use the remaining runs.
2. Per dimension, take the **median** score across judges, and keep the evidence from a judge whose score equals the median.
3. Total = sum of the median scores ÷ 28 × 100, rounded to one decimal.

## Step 4: Save and report

Write the snapshot:

```json
{
  "rubric": "<version from the rubric's frontmatter, e.g. 1>",
  "rubric_path": ".claude/rubric.md",
  "judge_runs": 1,
  "scored_at": "<ISO timestamp>",
  "items": {
    "<name>": {
      "kind": "command | skill",
      "total": 0.0,
      "dimensions": { "<dimension>": { "score": 0, "evidence": "..." } }
    }
  }
}
```

Report the snapshot path and a table of each one's total.
