---
description: Scan a project for its own commands, for the conventions and clean-code practices it follows, for its test setup (how tests map to source files, and its coverage threshold) and for how it is run locally (steps in order, ports, readiness checks, env vars), and write them to the project's config and rules.
disable-model-invocation: true
metadata:
  model-tier: Budget
---

# Scan: Commands, conventions, test setup and run steps

This command only conducts. It does none of the scanning itself, does not edit the steps' output files, and does not second-guess their results.

## Step 1: Scan

1. Run three subagents in parallel (see Subagents in `.claude/rules/harness/config.md`), each told to read and follow one of `.claude/commands/scan-commands.md`, `.claude/commands/scan-conventions.md` and `.claude/commands/scan-test-setup.md`, with `$ARGUMENTS` empty.
2. As soon as the `scan-commands` one finishes, without waiting for the other two, run a subagent told to read `.claude/commands/scan-run-steps.md` and follow it, with `$ARGUMENTS` empty and the project's commands counted as just scanned; it reads the commands `scan-commands` recorded, if any.
3. Wait for all four to finish.

## Step 2: Questions

A step that returns open questions (see "When you cannot ask" in `.claude/rules/harness/never-assume.md`) has saved its draft; keep the other steps' output as it is. Once all four have finished, ask the user every returned question together, then run each such step again as in Step 1, with its answers in `$ARGUMENTS`, and wait for it. Where you cannot ask the user, return all the questions, each with the step it came from, instead.

## Step 3: Report

Print each of the four steps' own report: what it wrote and where. If one failed, say which and why. List any questions still open, with the step each came from.
