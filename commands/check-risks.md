---
description: Read a change for likely bugs and security holes — such as a crash on empty input, an off-by-one, user input put unescaped into a query, a secret in code or a missing permission check — and write a report of each, quoting the exact line it is about. The change is a diff or patch file, the uncommitted changes (the default), the staged changes, a branch against its base, a pull request, or given paths. Use when a change needs a bug and security read before it is kept. Reports only: never edits code, and checks nothing but the changed lines (not a style or clean-code review).
argument-hint: "[<diff file> | staged | branch [<name>] [<base>] | <PR number or URL> | <path>...] [work item folder] (default: all uncommitted changes)"
disable-model-invocation: true
metadata:
  model-tier: Frontier
---

# Check risks

Read the change for likely bugs and security holes, and report each with the exact line it is about.

Report only: changes no file except the report, and runs no command but read-only git and, for a pull request, read-only `gh`. Judge the change by its code alone, never by what a report, plan or message says it does, even one already in your context.

Follow the never-assume rule in `.claude/rules/harness/never-assume.md`, but ask nothing: a finding is a concrete way the changed code goes wrong, with the input or state that sets it off. If the code shows no sign of it, or it is unclear whether the code goes wrong, do not flag it. Behaviour that is wrong only against an intent the code does not show (e.g. which value a reset returns to) is not a finding. Style, naming and clean-code principles are not findings.

## Step 1: Input

Take from `$ARGUMENTS`, in any order, a **work item folder** (per `.claude/rules/harness/work-items.md`; without one, create one as it says) and the **change**, which is exactly what one of these says and never anything else:

| `$ARGUMENTS`                         | The change                                                                                                                      | Its changed version            |
| ------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------- | ------------------------------ |
| empty                                | All uncommitted changes: staged, unstaged and untracked files.                                                                  | The files on disk              |
| a diff or patch file                 | The hunks in it.                                                                                                                | The files on disk when they hold its added lines; else the hunks alone |
| `staged`                             | Only the staged changes.                                                                                                        | The staged files (`git show :<path>`) |
| `branch [<name>] [<base>]`           | The commits on the branch (default: the current one) since it diverged from the base (default: the default branch, e.g. the remote's `HEAD`); for the current branch, its uncommitted and untracked changes too. | The branch's files; for the current branch, the files on disk |
| a PR number, `#<number>` or PR URL   | The pull request's diff, from `gh pr diff`.                                                                                     | Its head commit's files, by `git show` if the commit is local, else read-only `gh api` |
| one or more paths                    | Those files and folders, every line counted as changed.                                                                         | The files on disk              |

- A number is a pull request only when no path by that name exists.
- A base branch that cannot be determined, a path or file that does not exist, or a pull request `gh` cannot read: say which and stop.
- Outside a git repository, only a diff file and paths work. For any other form, say so and stop.

## Step 2: Find the change

1. List the change's files, kept to code files, test files included, deleted files left out (see `.claude/rules/harness/project-files.md`), and read their diff. For folder paths, list the files as that rule says.
2. If nothing is left, say there is no change to check and stop.

Read the code around each changed line and the code it calls, in the changed version, for context; flag only changed lines.

## Step 3: Look

- **Bugs**: a crash on empty, missing or null input; an off-by-one or boundary error; a wrong condition or operator; an error or failure path left unhandled; a resource never released; shared state changed without a guard where it runs concurrently; a wrong type or unit conversion.
- **Security holes**: outside input put unescaped into a query, command, path or page; a secret, key or credential in code; a missing permission or ownership check; sensitive data logged or returned; outside input trusted without validation where the code relies on it.

For each finding, record: `path:line`; that line, quoted exactly; its kind, `bug` or `security`; what goes wrong and the input or state that sets it off; a suggested fix.

## Step 4: Re-check

Drop every finding that fails any of these: its quoted line is exactly the line at that `path:line` in the changed version; it is a changed line; the line, with the code it calls, shows the problem; it is not a duplicate of another finding on the same line.

## Step 5: Write the report

The file is `risks-report.md` in the folder if it has none, else the first of `risks-report-2.md`, `risks-report-3.md`, … that does not exist. Write it even when there are no findings.

```markdown
# Risks report

Change: <the form, with the file, branch and base, PR or paths> · HEAD: <short SHA>[ + uncommitted] · Date: <YYYY-MM-DD>

Files checked: <n> · Bugs: <n> · Security: <n>

## Findings

### <path>

- [<path>:<line>](<link>#L<line>) · **<bug | security>**: `<the line, quoted>` — <what goes wrong, and what sets it off>. Fix: <suggested fix>.
```

- One `###` section per file with findings, in path order; findings in line order. `<path>` is relative to the project root, or the repository's root for a pull request; `<link>` is the file relative to the report's folder; where the changed version is not on disk, write `<path>:<line>` without a link.
- Outside a git repository, leave out `HEAD`; add `+ uncommitted` when the change includes uncommitted changes.
- No severity levels.
- With no findings, replace the Findings section with a line saying none were found.

## Step 6: Report

Print only one line with the files checked and the findings by kind, then the report's path. When stopped before writing a report, print only why.
