---
description: Take requirements (a prompt, ticket description or requirements file) all the way to implemented, tested, checked and verified changes: write-spec, then write-plan alongside capture-evidence before the change, then implement-requirements alongside write-test-plan and update-tests, then test-changes, then check-requirements with its gaps fixed automatically, then check-clean-code and check-risks in fresh contexts, one round of fixes for the findings the user picks (code by implement-requirements alongside tests by write-test-plan and update-tests), a last test-changes pass, and capture-evidence after the change, ending in a verification report of before and after images and manual steps. Records its progress in the work item folder, so it can resume, run in the background and report its status.
argument-hint: "<requirements text or file> | <work item folder> [answers] | status [work item folder]"
disable-model-invocation: true
metadata:
  model-tier: Frontier
---

# Dev: Requirements → Spec → Plan → Before images → Code and tests → Test → Requirements check → Review → Fixes → After images

Run the requirements in `$ARGUMENTS` through these steps, each but the first and last a command file in `.claude/commands/` that you read and follow, passing each one's output on. Steps that do not depend on each other run in parallel:

1. Input: takes the requirements, a work item folder to resume, or `status`.
2. `write-spec`: turns the requirements into a final, unambiguous spec.
3. `write-plan`: turns the spec into a plan of the code change, in tasks grouped into waves. Runs alongside Step 4.
4. `capture-evidence` in `before` mode: captures the views the spec's image criteria name, on the code before the change.
5. Two streams at once: `implement-requirements` writes the code from the plan; `write-test-plan` plans the tests from the spec, then `update-tests` writes them.
6. `test-changes`: runs the related tests, has the code fixed until every test the change broke passes, and meets the coverage threshold.
7. `check-requirements`: checks the change against the spec and plan. Its gaps are fixed automatically (code by `implement-requirements` alongside tests by `write-test-plan` then `update-tests`), `test-changes` runs again and it checks again, at most 2 rounds.
8. `check-clean-code` and `check-risks`, at once, each in a fresh context: check the change against the clean-code rules and for likely bugs and security holes; the clean-code findings go only into the which-to-fix question and the run record, never a report file. The user chooses which findings to fix.
9. Fixes, one round: `implement-requirements` fixes the chosen findings in code files alongside `write-test-plan` then `update-tests` for those in test files, and `test-changes` runs again.
10. `capture-evidence` in `after` mode: captures the same views on the changed code and writes the verification report. A criterion it finds not proven gets one fix round (code by `implement-requirements`, then `test-changes`) and is captured again.
11. Report: sums up the run.

This command only conducts. It does none of the steps' work itself, edits none of their output files, and does not second-guess their results; the only files it writes are the run record, the starting diff and the change diff (Step 8). Each step's own rules apply while it runs, including its questions to the user. It may run as a background subagent (see `.claude/rules/harness/delegation.md`).

## Run record

The run record is `dev-run.md` in the work item folder, made from `.claude/assets/dev/dev-run-template.md`. Keep it current:

- Before a step starts, set it `in progress` and tell the user in one line which step is starting.
- When it ends, set it `done`, or `failed` with why, with the paths it produced and a one-line outcome.
- Record every round count under "Rounds" as it changes, the rounds of the steps you follow included: `write-plan`'s red-team rounds, and each `test-changes` run's fix and coverage rounds.
- Record every decision the user makes (those a step reports, and the answers to this command's own questions), and which findings the user chose to fix.

## Questions

Where the user cannot be asked directly, a step that needs them stops with its draft saved and returns its open questions (see "When you cannot ask" in `.claude/rules/harness/never-assume.md`); so does this command's own question in Step 8. A step stopped on open questions, `write-test-plan` stopping without a test plan included, is `waiting on user`, never `done`, until they are answered.

- **When you can ask the user:** ask them, record the answers as decisions, and run the step again with the answers added to its input.
- **When you cannot:** set the step `waiting on user`, put its questions under "Waiting on user" in the run record, wait for any step running alongside it to finish and record it, then stop and return the questions. The run is picked up again on the work item folder with the answers: see "Resuming".

## Step 1: Take the input

- If `$ARGUMENTS` is empty, ask the user for the requirements.
- If `$ARGUMENTS` is `status`, alone or followed by a work item folder: with the folder, print its run record's steps, rounds and open questions; without one, print one line per work item folder that holds a `dev-run.md`: the folder, its first step not `done`, and that step's status. Run no step and change no file.
- If `$ARGUMENTS` is an existing work item folder (inside the `work-items` path; see `.claude/rules/harness/config.md`), or a file inside one, resume that work item with any answers that follow it: see "Resuming".
- Otherwise, treat `$ARGUMENTS` as the requirements. Create a work item folder (see `.claude/rules/harness/work-items.md`). Save the starting diff (see `.claude/rules/harness/temp-and-git.md`) in it by running, from the project root, `bash .claude/assets/dev/write-diff.sh <work-items path> <folder>/starting-diff.patch`; it writes the file only when the project has uncommitted changes. Create the run record, Step 1 `done` and every other step `not started`. Then start at Step 2.

## Step 2: Spec

1. Read `.claude/commands/write-spec.md` and follow it, with `$ARGUMENTS` standing for the work item folder and the requirements: the file path if one was given, otherwise the text exactly as the user wrote it.
2. Let it run to completion, including all its questions to the user.
3. Take the spec file path from its report. Continue only when the spec's status is `final`. If the user stops before that, stop here and report where the spec was left.

## Step 3: Plan

Neither this step nor Step 4 needs the other's output, and neither changes the code: start Step 4 as a subagent (see Subagents in `.claude/rules/harness/config.md`), then do this step while it runs.

1. Read `.claude/commands/write-plan.md` and follow it, with `$ARGUMENTS` standing for the spec file path and the work item folder.
2. Let it run to completion, including any questions it asks.
3. Take the plan file path from its report. If it stops without writing a plan, wait for Step 4, then stop here and report why.

## Step 4: Before images

1. Run a subagent told to read `.claude/commands/capture-evidence.md` and follow it, with `$ARGUMENTS` standing for `before`, the spec file path, the work item folder and, if the folder has one, `starting-diff.patch`.
2. Let it run to completion, including any questions it asks, and take the report path from its output. Start Step 5 only once this step and Step 3 are both done.

## Step 5: Code and tests

Run two streams in parallel as subagents (see Subagents in `.claude/rules/harness/config.md`), each told to read and follow its command files, and wait for both to finish. The run record tracks Code, Test plan and Tests apart.

- **Code.** Read `.claude/commands/implement-requirements.md` and follow it, with `$ARGUMENTS` standing for the plan file path and the work item folder.
- **Tests.** Read `.claude/commands/write-test-plan.md` and follow it, with `$ARGUMENTS` standing for the spec file path, the plan file path and the work item folder. Then read `.claude/commands/update-tests.md` and follow it, with `$ARGUMENTS` standing for the test plan path from its report and the work item folder. If `write-test-plan` stops without writing a test plan for any reason but open questions, take its report and end this stream, recording Test plan and Tests `done` with why.

Let each run to completion, including any questions it asks, and take their reports.

## Step 6: Test

1. Read `.claude/commands/test-changes.md` and follow it, with `$ARGUMENTS` standing for the work item folder, the spec and plan file paths, and, if the folder has one, `starting-diff.patch`.
2. Let it run to completion and take its report. If it reports nothing, go on.

## Step 7: Requirements check

1. Run a new subagent, one that took no part in writing the code, told to read `.claude/commands/check-requirements.md` and follow it, with `$ARGUMENTS` standing for the spec file path, the plan file path, the work item folder and, if the folder has one, `starting-diff.patch`. Take the report path and the gaps from its output.
2. With no gaps, or after 2 fix rounds, go to Step 8, keeping any gaps left for the report.
3. Otherwise, run a fix round: add one to its count, then run in parallel as subagents, as in Step 5, the streams the gaps need, and wait for them:
   - **Code gaps.** Read `.claude/commands/implement-requirements.md` and follow it, with `$ARGUMENTS` standing for each requirement, criterion or constraint with a code gap, quoted in full from the spec with what the report says is missing, and the work item folder.
   - **Test gaps.** Read `.claude/commands/write-test-plan.md` and follow it, with `$ARGUMENTS` standing for the spec file path, the plan file path, the work item folder and the IDs with a test gap as under-tested. Then read `.claude/commands/update-tests.md` and follow it, with `$ARGUMENTS` standing for the test plan path from its report and the work item folder. If `write-test-plan` stops without writing a test plan for any reason but open questions, take its report.
4. If neither changed a file, go to Step 8 with the gaps left. Otherwise follow `.claude/commands/test-changes.md` again, as in Step 6, and go back to 1.

## Step 8: Review

1. Write `change.patch` in the work item folder, replacing any there: the changes this run made, as the diff from the original code (`HEAD` plus the folder's `starting-diff.patch`, if any; see `.claude/rules/harness/temp-and-git.md`) to the project as it is now. Run, from the project root, `bash .claude/assets/dev/write-diff.sh <work-items path> <folder>/change.patch`, adding `<folder>/starting-diff.patch` when the folder has one.
2. Run two new subagents in parallel, neither of which took part in writing the code: one told to read `.claude/commands/check-clean-code.md` and follow it, with `$ARGUMENTS` standing for `no-report` and `change.patch`; the other told to read `.claude/commands/check-risks.md` and follow it, with `$ARGUMENTS` standing for `change.patch` and the work item folder. Take the clean-code findings from the first's output, and the risks report path from the second's; read the findings from that report.
3. With no findings in either, mark Step 9 `done` with nothing to fix and go to Step 10.
4. List the findings of both together, one line each: the principle or the kind (`bug`, `security`), `path:line`, what is wrong. Ask the user once, with `AskUserQuestion`, which to fix: all, some (they name which) or none. Record each finding, in full, as fix or leave.

## Step 9: Fixes

1. Unless the answer was none, set the review fix round count to 1: this is the only round, and a rerun of this step is the same round. Split the chosen findings into those in test files and those in code files, then run in parallel as subagents, as in Step 5, the streams they need, each once, and wait for them. Pass each finding with its principle or kind, `path:line` and description, and the work item folder.
   - **Code files.** Read `.claude/commands/implement-requirements.md` and follow it, with `$ARGUMENTS` standing for these findings as requirements.
   - **Test files.** Read `.claude/commands/write-test-plan.md` and follow it, with `$ARGUMENTS` standing for these findings as what to change; then read `.claude/commands/update-tests.md` and follow it, with `$ARGUMENTS` standing for the test plan path from its report. If `write-test-plan` stops without writing a test plan for any reason but open questions, take its report.
2. If any of them changed a file, follow `.claude/commands/test-changes.md` again, as in Step 6, and take its report; every test the fixes broke must pass again. Run neither stream, `check-clean-code` nor `check-risks` again.

## Step 10: After images

1. Run a subagent told to read `.claude/commands/capture-evidence.md` and follow it, with `$ARGUMENTS` standing for `after`, the spec file path, the work item folder and, if the folder has one, `starting-diff.patch`. Let it run to completion, including any questions it asks, and take the report path and the criteria not proven from its output.
2. With none not proven, or after 1 fix round, go to Step 11, keeping any left for the report.
3. Otherwise, run a fix round: add one to its count, then read `.claude/commands/implement-requirements.md` and follow it, with `$ARGUMENTS` standing for each criterion not proven, quoted in full from the spec with what its after image shows instead, and the work item folder.
4. If it changed no file, go to Step 11. Otherwise follow `.claude/commands/test-changes.md` again, as in Step 6, and go back to 1.

## Step 11: Report

For steps finished in an earlier session, take what to report from the run record. Set this step `done` once reported. Report:

- the work item folder, with the paths of the run record, the spec, plan, test plans, each checklist and each report written;
- the verification report's path (`verification.md`), its counts of proven, not proven and manual, each criterion still not proven after the fix round, and each one the user must check by hand;
- the files changed, created or deleted, code and tests apart;
- the plan's red-team outcome, and every round count in the run record;
- per checklist, how many items are ticked out of the total, and any that could not be met, with why;
- from `update-tests`: the tests written, changed and deleted, and any case not carried out, with why;
- from the first test report: the tests already failing, the tests the change broke and whether they were fixed, and the coverage against any threshold, with the tests added for it;
- from the last requirements check: the counts of met, partial and missing, the gaps left after the fix rounds, the scope creep, and the plan tasks not done, partial or changed;
- the risks report path, and any findings left unfixed (not chosen, or that `implement-requirements`, `write-test-plan` or `update-tests` could not fix), with why;
- from the last test report, after the fixes: the same items as from the first;
- the decisions the user made along the way.

## Resuming

Read the folder's `dev-run.md` and start at the first step that is not `done` (all `done`: Step 11 again), taking the paths earlier steps produced from it:

| Status            | Then |
| ----------------- | ---- |
| `waiting on user` | With answers in `$ARGUMENTS`: record them as decisions, clear "Waiting on user", and go on with them, as "Questions" says; Step 8 goes on to Step 9 with the answer. Without answers: ask its questions again, or, if you cannot, return them again. |
| `in progress`, `failed` | Run the step again from its start, keeping its round count. |
| `not started`     | Run it. |

Rerun with what is already in the folder: Step 2 passes the existing spec, to continue in place from its open questions; Step 3 passes the existing plan, if any, to continue in place; of Steps 3 and 4, only those not `done` run, alongside each other when both do; Step 5 runs only its parts not `done`, Tests starting at `update-tests` when the test plan is done.

Without a run record, start from the first step the folder shows is not finished, then create the run record with the steps before it `done`:

| Folder contains | Start at |
| --------------- | -------- |
| no `spec.md` | Step 2 |
| `spec.md` with `Status: draft` | Step 2, passing the existing spec so it continues from its open questions |
| final `spec.md`, no `plan.md` | Step 3, with Step 4 alongside |
| `plan.md` | Step 4 (`capture-evidence` takes the before images from the original code even if it has changed; then both streams run afresh: `implement-requirements` with a new checklist, building on the code as it stands, and `write-test-plan` with a new test plan; the steps after it then run again) |

A resumed run uses that folder as the work item folder and never creates one. It never saves a starting diff; it uses the folder's `starting-diff.patch` when there is one. Tell the user which step you are resuming from before you start.
