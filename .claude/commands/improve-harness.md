---
description: Improve this repo's harness commands and skills end to end — score them, find similar ones and adopt what they do better, score again, keep only changes that raised the score, and write a report.
argument-hint: [command or skill names…]
disable-model-invocation: true
metadata:
  model-tier: Budget
---

# Improve harness: score → find → adopt → score → report

Run one improvement pass over this repo's harness commands and skills named in `$ARGUMENTS`, or all of them if none are named. A harness command is `commands/<name>.md`, its files that file and its `assets/<name>/` folder, if any; a harness skill is `skills/<name>/`, its files that folder.

Each step is a command file in `.claude/commands/` that you read and follow, with `$ARGUMENTS` standing for what the step passes.

## Rules

- One rubric version for the whole run, noted in Step 1. If the `version` in `.claude/rubric.md`'s frontmatter changes during the run, stop.
- Never edit the rubric (`.claude/rubric.md`), `.claude/rules/skill-conventions.md` or `.claude/config/improve-harness.yaml`.
- A change is kept only if it raised the command's or skill's score. Otherwise its files are restored exactly as they were.

## Step 1: Plan the run

1. Note the rubric version from the `version` key in `.claude/rubric.md`'s frontmatter.
2. Read `.claude/config/improve-harness.yaml`: `max_sources_total`, `min_sources_per_item`, `max_sources_per_item`.
3. Names: those in `$ARGUMENTS`, or every `commands/<name>.md` and every folder in `skills/` with a `SKILL.md`. If a named one does not exist, or a name is both a command and a skill, stop and say which.
4. Max names per run = `max_sources_total ÷ min_sources_per_item`, rounded down. If there are more names than that, tell the user the maximum is reached and ask them to run again with a list of at most that many. Stop.
5. Sources per name = `max_sources_total ÷ number of names`, rounded down, then raised to `min_sources_per_item` or lowered to `max_sources_per_item` if outside that range.
6. Create the run folder `.claude/benchmarks/<YYYY-MM-DD-HHMM>/`.
7. Copy each one's files to `<run folder>/originals/` under the same paths (`commands/<name>.md` and `assets/<name>/`, or `skills/<name>/`), so they can be restored exactly.

Tell the user the names, the sources per name and the run folder before continuing.

## Step 2: Score before, and find similar ones

Neither needs the other's output: start the finding as a subagent, then score while it runs, and wait for both.

- **Find.** A subagent, on the model `model-tiers` in `.claude/config/settings.yaml` maps that file's `metadata.model-tier` to, told to read `.claude/commands/find-similar.md` and follow it, with `$ARGUMENTS` standing for the run folder, the sources per name and the names. It saves similar ones to `<run folder>/sources/`.
- **Score.** Read `.claude/commands/score-harness.md` and follow it, with `$ARGUMENTS` standing for `<run folder>/before.json` and the names.

## Step 3: Adopt improvements

Read `.claude/commands/adopt-improvements.md` and follow it, with `$ARGUMENTS` standing for the run folder and the names. It improves ours and writes `<run folder>/findings/`.

## Step 4: Score after

Read `.claude/commands/score-harness.md` and follow it, with `$ARGUMENTS` standing for `<run folder>/after.json` and the names. Score every name in the run, changed or not, so both snapshots cover the same ones.

## Step 5: Keep or revert

For each name:

- If its total in `after.json` is higher than in `before.json`, **keep** the change.
- Otherwise, **revert**: replace its files with their copies from `<run folder>/originals/`: for a command, `commands/<name>.md`, and `assets/<name>/` (removed if the original had none); for a skill, `skills/<name>/`. Files the adoption added go with them.

Write `<run folder>/decisions.json`: `{ "<name>": "kept" | "reverted" }`.

## Step 6: Report

Read `.claude/commands/write-improvement-report.md` and follow it, with `$ARGUMENTS` standing for the run folder. Then tell the user the report path, the average before and final scores, and which were kept or reverted.
