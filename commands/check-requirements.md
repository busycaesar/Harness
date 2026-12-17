---
description: Check the uncommitted changes against the requirements they were made for and write a report: for each requirement, acceptance criterion and constraint, the code that meets it and the test that covers it, quoted by `path:line`, and whether it is met, partial or missing; the changed code no requirement traces to; and, given a plan, each of its tasks as done, partial, not done or changed. Use when a change must be checked against what it was meant to do, by a reader that did not write it. Reports only: never edits code or tests.
argument-hint: "<spec or requirements path> [plan path] [work item folder] [starting diff file]"
disable-model-invocation: true
metadata:
  model-tier: Frontier
---

# Check requirements

Check whether the uncommitted changes do what their requirements ask and their plan planned, and report every gap with the code that shows it.

Report only: changes no file except the report, and runs no command but read-only git and, to check whether code meets a condition, a one-off command that changes no file, runs no test and needs no network or long-running service (see `.claude/rules/harness/proofs.md`), such as a checklist proof's command. Judge the code and tests on disk, never what a report, plan or message says they do, even one already in your context.

Follow the never-assume rule in `.claude/rules/harness/never-assume.md`, but ask nothing: every verdict cites what it rests on, and where the code leaves it unclear whether a condition holds, the verdict is `partial`, with what is unclear.

## Step 1: Input

Take from `$ARGUMENTS`, in any order:

- **Requirements** (required): a spec or requirements file. If it is a derived document, such as a plan, that points to its source requirements, use that source. A document that states requirements with IDs itself, such as a spec, is the requirements, even when it quotes its source. With none, or one that cannot be read, say so and stop.
- **A plan**: a document of tasks, each with the requirements it covers, its files and units.
- **A work item folder**: per `.claude/rules/harness/work-items.md`; without one, create one as it says.
- **A starting diff**: a file holding the starting diff (see `.claude/rules/harness/temp-and-git.md`). Hunks that appear unchanged in it were there before this change and are not checked as part of it.

## Step 2: Find the change

1. Outside a git repository, say so and stop.
2. List the uncommitted code changes (see `.claude/rules/harness/project-files.md`), test files and deleted files included, and read their diff. Leave out the starting diff's hunks.
3. If nothing is left, say there is no change to check and stop.

## Step 3: Trace each requirement

List the requirements, acceptance criteria and constraints by ID (see `.claude/rules/harness/work-items.md`). For each:

- **Code**: the code that meets it, changed or already there, as `path:line` with that line quoted.
- **Test**: the test that asserts its observable result, as `path:line` with the test's name. A test that only runs the code, or asserts something else, does not count. A requirement a test plan in the folder lists as not tested, with why, needs no test: cite that instead.
- **Verdict**: `met` when the code meets every condition it states and its test, if it needs one, exists; `partial` when one of the two falls short; `missing` when no code meets it.
- **Gap**: for `partial` and `missing`, `code`, `test` or both, and what exactly is missing.

## Step 4: Scope creep

List each changed hunk that no requirement traces to, directly or through a plan task or test plan case: `path:line` range and what it does.

## Step 5: Plan tasks

With a plan, judge each task by reading its files and units: `done` (every file and unit as planned, and its "Done when" holds by inspection), `partial`, `not done`, or `changed` (done another way: say how). Cite the `path:line` each verdict rests on.

## Step 6: Re-check

Before writing, re-read every `path:line` cited: the line exists on disk and shows what the verdict says. Correct or drop any that fails.

## Step 7: Write the report

The file is `requirements-check.md` in the folder if it has none, else the first of `requirements-check-2.md`, `requirements-check-3.md`, … that does not exist.

```markdown
# Requirements check

Requirements: <path> · Plan: <path or none> · HEAD: <short SHA> + uncommitted · Date: <YYYY-MM-DD>

## Summary

Met: <n> · Partial: <n> · Missing: <n> (of <n> IDs: <n> requirements, <n> criteria, <n> constraints) · Scope creep: <n> · Tasks done: <n> of <n>

## Requirements

| ID      | Verdict | Code                  | Test                        | Gap                       |
| ------- | ------- | --------------------- | --------------------------- | ------------------------- |
| R1.AC1  | met     | `path:line` `<line>`  | `path:line` <test name>     | —                         |

## Scope creep

- `path:line-line`: <what it does>.

## Plan tasks

| Task | Verdict | Evidence    | Note |
| ---- | ------- | ----------- | ---- |
| T1   | done    | `path:line` | —    |
```

Leave out "Plan tasks" without a plan; write "None" under an empty section.

## Step 8: Report

Print only: the report's path; the counts from its summary; each `partial` or `missing` ID with its gap (`code`, `test` or both) and what is missing; and each task not `done`.
