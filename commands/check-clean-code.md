---
description: Check code against the project's clean-code rules and write a Markdown report of every place that breaks one. Use when asked to check a diff or patch file, the uncommitted changes (the default), the staged changes, a branch against its base, a pull request, given paths, or the whole codebase against those rules. With `no-report`, prints the findings instead of writing the report. Reports only: never edits code, and checks nothing the rules do not state (not a bug hunt or general review).
argument-hint: "[no-report] [<diff file> | staged | branch [<name>] [<base>] | <PR number or URL> | all | <path>...] (default: all uncommitted changes)"
disable-model-invocation: true
metadata:
  model-tier: Mid
---

# Clean code check

Check code against the clean-code rules and write a report of what breaks them.

Report only: changes no file except the report (none with `no-report`), and runs no command but read-only git and, for a pull request, read-only `gh`.

## Never assume

Follow the never-assume rule in `.claude/rules/harness/never-assume.md`. Every finding traces to a specific principle in a rule file read in Step 1; check no other rules. If it is unclear whether code breaks a principle, do not flag it.

## Step 1: Settings

1. If the first word of `$ARGUMENTS` is `no-report` and no path by that name exists, take it off: this run writes no report and prints its findings instead (Steps 4 and 5). The rest of `$ARGUMENTS` is the scope.
2. Unless `no-report` was given, read the `clean-code` path (see `.claude/rules/harness/config.md`). An existing report at that path is replaced.
3. Read `max_parallel_tasks` (see `.claude/rules/harness/config.md`).
4. Read the `clean-code-rules` path (see `.claude/rules/harness/config.md`). This is the rules folder; read every file in it.
5. Read the `project-rules` path (see `.claude/rules/harness/config.md`). If it exists, read every rule file under it, including its `conventions/` and `clean-code/` folders. Where a project rule conflicts with a rules-folder principle, the project rule wins: check against the project rule, not the other.
6. If neither holds a rule file, say so and stop.

## Step 2: Find the code to check

Take the scope from `$ARGUMENTS`, after Step 1 took off any `no-report`:

| `$ARGUMENTS`                       | Checks                                                                                                                          | Its changed version                                                    |
| ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| empty                              | All uncommitted changes: staged, unstaged and untracked files.                                                                  | The files on disk                                                      |
| a diff or patch file               | The hunks in it.                                                                                                                | The files on disk when they hold its added lines; else the hunks alone |
| `staged`                           | Only the staged changes.                                                                                                        | The staged files (`git show :<path>`)                                  |
| `branch [<name>] [<base>]`         | The commits on the branch (default: the current one) since it diverged from the base (default: the default branch); for the current branch, its uncommitted and untracked changes too. | The branch's files; for the current branch, the files on disk |
| a PR number, `#<number>` or PR URL | The pull request's diff, from `gh pr diff`.                                                                                     | Its head commit's files, by `git show` if the commit is local, else read-only `gh api` |
| one or more paths                  | Those files and folders, in full.                                                                                               | The files on disk                                                      |
| `all`                              | The whole codebase, in full.                                                                                                    | The files on disk                                                      |

- A number is a pull request only when no path by that name exists.
- A given path or file that does not exist, or a pull request `gh` cannot read: say which and stop.
- Find the default branch with read-only git, e.g. the remote's `HEAD`. Never assume a branch name; if it cannot be determined, ask the user.
- For `all` and folder paths, list the files as `.claude/rules/harness/project-files.md` says.
- Outside a git repository, only a diff file, paths and `all` work. For any other scope, say so and stop.
- Check only code files, test files included. Skip deleted files and anything that is not the project's own code (see `.claude/rules/harness/project-files.md`). If it is unclear whether a file is generated or vendored, ask the user.
- For every scope but paths and `all`, check only the changed lines, in the changed version. Read the surrounding code for context, but do not flag code the changes did not touch. An untracked file counts as entirely changed.
- For those scopes, the project's existing style wins: never flag a changed line that matches the style of the code around it (its file, else its siblings), even where that style breaks a principle. That style is an existing problem, not a finding against the change.

If there is nothing to check, say so and stop.

## Step 3: Check

Read each file and judge it against every rule. For each finding, record:

- the file and line, as the line number in its changed version;
- the rule file and the principle it breaks, by its name in that file;
- what is wrong, in one line;
- a suggested fix.

If two principles pull opposite ways on the same code, record one finding naming both (counted under each rule file), and give both fixes without choosing.

For `all` on a large codebase, split the files across read-only subagents (see `.claude/rules/harness/config.md`). Each returns its findings.

Before writing, re-check every finding, the subagents' included, and drop any that fails:

- the principle's text in its rule file covers this exact code, not just its spirit;
- the line exists in the changed version and, for a change scope, is a changed line that does not match the style of the code around it;
- it is not a duplicate of another finding on the same line and principle.

## Step 4: Write the report

With `no-report`, write no file and go to Step 5. Otherwise write the report, even when there are no findings:

```markdown
# Clean code report

Scope: <scope, with its file, paths, branch and base, or PR if any> · HEAD: <short SHA>[ + uncommitted] · Date: <YYYY-MM-DD>

## Summary

Files checked: <n>

| Rule file   | Findings |
| ----------- | -------- |
| <rule file> | <n>      |

## Findings

### <path>

- [<path>:<line>](<link>#L<line>) · **<principle>** (<rule file>): <what is wrong>. Fix: <suggested fix>.
```

- The header records what code the report was made against, so a reader can tell when it no longer matches: `HEAD` is the short SHA of the commit checked out; add `+ uncommitted` when the checked code included uncommitted changes. For `branch`, the base is followed by `@ <short merge-base SHA>`. Outside a git repository, leave out `HEAD`.
- The summary has one row per rule file read in Step 1, including those with no findings: a rules-folder file by its name without `.md`, a project rule file by its path under the project rules folder without `.md` (e.g. `conventions/naming`).
- One `###` section per file with findings, in path order; findings in line order.
- `<path>` is relative to the project root, or the repository's root for a pull request. `<link>` is the same file relative to the report's folder, so the link opens from a Markdown preview; where the changed version is not on disk, write `<path>:<line>` without a link.
- No severity levels.
- With no findings, replace the Findings section with a line saying the checked code breaks none of the rules.

## Step 5: Report

Print only one line with the files checked, the total findings and the findings per rule file, then the report's path; with `no-report`, in its place each finding, in path then line order, as `<path>:<line> · **<principle>** (<rule file>): <what is wrong>. Fix: <suggested fix>.` When the command stopped before Step 4, print only why.
