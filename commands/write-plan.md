---
description: Plan how to implement technical requirements that already exist — a feature, change, ticket body, prompt or requirements file. Researches the codebase in depth, settles the technical approach, and writes a plan of file-specific tasks grouped into waves, where tasks in the same wave can run in parallel; a risky plan is red-teamed by a fresh reviewer before it is saved. Use when the what is known and the how is needed; not for deciding what to build, and not for making the change itself. Plans the code change only, never its tests. Produces a plan document only; never writes code.
argument-hint: "<requirements text or path to a requirements file> [work item folder]"
disable-model-invocation: true
metadata:
  model-tier: Frontier
---

# Plan: Requirements → Implementation Plan

Turn the requirements in `$ARGUMENTS`, apart from any work item folder, in any form, into a plan that can be carried out without making any further decisions. The plan says **how**: which files change, the shape of the code in them, in what order, and which work can run in parallel. Write no code. If no requirements are given, ask for them and stop until they are.

## The one rule: never assume

Follow the never-assume rule in `.claude/rules/harness/never-assume.md` for every task and decision in the plan. Where the requirements are unclear in a way that changes the plan, ask; do not guess.

## Step 1: Set up the plan file

1. Read the `work-items` path (see `.claude/rules/harness/config.md`).
2. The folder is the work item folder given in `$ARGUMENTS`; without one, create one as `.claude/rules/harness/work-items.md` says.
3. The plan file is `plan.md` in the folder. If it already exists and the input does not say to continue it in place, ask the user whether to update it in place, keeping its task and decision IDs, or, when no folder was given, plan in a new work item folder. Do not overwrite without that answer.
4. Read `max_parallel_tasks` (see `.claude/rules/harness/config.md`).

## Step 2: Understand the requirements

1. Read the requirements in full.
2. List them as numbered requirements, with IDs as `.claude/rules/harness/work-items.md` says.
3. Look for gaps that **block planning**: behaviour you cannot plan without knowing, contradictions, undefined terms. Check the codebase first; ask the user only what it does not answer, all such gaps in one round.
4. If a blocking gap stays unanswered, write no plan: report the open gaps and stop.

## Step 3: Research the codebase in depth

For every requirement, find out:

- **Where the change lands**: the exact files, modules, components, endpoints or tables involved.
- **Patterns to follow**: how similar features are already built. The plan follows existing conventions.
- **Call sites and imports**: who uses the code that will change. This sets the order of the work and reveals knock-on changes.
- **Where new files belong**: next to their closest existing equivalent.
- **Project commands**: build and lint or type-check commands. Take them from the `project-commands` file (see `.claude/rules/harness/config.md`), or from the project's rules, build manifests or CI config where they state one. Never invent one; where none states one, write `none recorded`.

Stop researching a requirement once each item above is confirmed for it. Record what matters under "Codebase context", each item with a `path:line` reference.

## Step 4: Settle the approach

Decide how each requirement will be built. The design follows the project's rules in `.claude/rules/`; where a rule decides a split, a signature or a placement, the Decision names that rule.

- **Decide yourself** when the codebase has one clear way of doing it. Record it as a Decision with the `path:line` you followed.
- **Ask the user** when the choice has real consequences:
  - adding a dependency;
  - designing or changing a public API, schema or data format;
  - several workable approaches with different trade-offs;
  - touching code or behaviour the requirements did not mention.

  Use the `AskUserQuestion` tool, give the concrete options, and say which you recommend and why. Record the answer as a Decision.

## Step 5: Break the work into tasks

1. **Contracts first.** Shared types, interfaces, schemas, API shapes or migrations that several pieces depend on become their own early tasks. Once they are fixed, the work that uses them can run in parallel.
2. **One task = one agent session.** A task is small enough for one agent to finish and check on its own.
3. **No tests.** The plan covers the code change only: no task writes, changes or runs a test, and no "Done when" needs one.
4. **Design the units.** Decide whether the logic is a class, a set of functions or a module, and whether it gets its own file or goes into an existing one, and where. List every new or changed public or shared function, class or module as a unit: name, signature and a one-sentence responsibility. Private helpers and function bodies are not planned. A unit that another task uses has an exact name and signature, since tasks in the same wave run in parallel. For every existing public unit whose signature changes, record under "Signature impact" its old and new signature and every caller found in Step 3, as `path:line`.
5. For each task, record everything in the template: wave, requirements covered, files with `(create)` or `(modify)`, units, dependencies, approach, and a checkable "Done when" that uses only recorded commands or an inspection of the code, citing code by its content (a function or identifier), never by line number.

A task **owns** the files it lists. No other task in the same wave may touch them.

## Step 6: Group the tasks into waves

1. Build the dependency graph from each task's "Depends on".
2. Wave 1 holds the tasks with no dependencies. Each later wave holds the tasks whose dependencies are all in earlier waves.
3. Within a wave, no two tasks may depend on each other or share a file. If two tasks need the same file, merge them or move one to a later wave and add the dependency.
4. No wave may hold more than `max_parallel_tasks` tasks. Split an oversized wave into consecutive waves.
5. Draw the waves as the Mermaid diagram from the template, with one subgraph per wave and an arrow for every dependency, and fill in the wave table.

## Step 7: Self-check

Fix the plan until every item holds:

- [ ] Every requirement is covered by at least one task.
- [ ] Every task covers at least one requirement. Nothing is planned that the requirements did not ask for.
- [ ] Every place a requirement names (a file, screen, endpoint, command, field or message) is touched by a task, or a Decision says why it needs no change.
- [ ] Every file a task names was confirmed in the codebase, or is marked `(create)`.
- [ ] No dependency cycles. No task depends on a task in the same or a later wave.
- [ ] No two tasks in a wave share a file, and no wave exceeds `max_parallel_tasks`.
- [ ] Every task has a checkable "Done when" that names the recorded command or the inspection that proves it.
- [ ] No line defers, stubs or shrinks a requirement ("placeholder", "for now", "v1"), and no line decides nothing ("TBD", "handle edge cases", "add validation as needed").
- [ ] The design follows `.claude/rules/`.
- [ ] Every unit another task uses has one exact name and signature, spelled the same in every task.
- [ ] Every public unit whose signature changes is under "Signature impact", and every caller the change breaks is in a task's files.
- [ ] Every decision says why, and who decided.

## Step 8: Red-team a risky plan

Only when the plan changes or removes an existing exported unit, endpoint or command (adding a new one does not count), changes a database schema or stored data, or touches more than 5 files or more than one project section (see `.claude/rules/harness/project-sections.md`). Otherwise skip this step and record it under "Red-team" as skipped.

At most 2 rounds, each:

1. Run a new subagent (see Subagents in `.claude/rules/harness/config.md`) told to only read, and give it only the requirements, the draft plan and this rule: a task may use a unit another task in its wave creates when the plan gives that unit's exact name and signature, and that is not a wrong order. It lists the plan's holes (a requirement no task meets, a caller or file the plan misses, a task that fails as written, a wrong order, stored data left with no path to the new shape), each with its `path:line` evidence, what goes wrong and whether it blocks the plan; or it signs off. Drop any hole without `path:line` evidence.
2. Signed off: end the rounds. Otherwise fix each blocker in the plan, asking the user only for the choices Step 4 says to ask about, then run Step 7 again.

Record each hole under "Red-team", with what was done about it; a hole that does not block is recorded, not fixed.

## Step 9: Save and report

Write the plan from `.claude/assets/write-plan/plan-template.md` to the plan file. Report the path, the number of tasks and waves, the red-team outcome (skipped, signed off, or the holes left), and any decisions the user made.
