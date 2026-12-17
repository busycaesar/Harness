---
description: Review a change against the clean-code rules and for likely bugs and security holes, by running check-clean-code and check-risks at once, each in a fresh context, on the same change: a diff or patch file, the uncommitted changes (the default), the staged changes, a branch against its base, a pull request, or given paths. Lists both checks' findings together in chat, each with its path:line. Reports only: never edits code and never comments on a pull request.
argument-hint: "[<diff file> | staged | branch [<name>] [<base>] | <PR number or URL> | <path>...] [work item folder] (default: all uncommitted changes)"
disable-model-invocation: true
metadata:
  model-tier: Budget
---

# Review changes: Clean code and risks

Review the change `$ARGUMENTS` names against the clean-code rules and for likely bugs and security holes, and list the findings together.

This command only conducts. It does none of the checking itself, writes no file, does not second-guess the checks' results, and never posts to a pull request. Each check is a command file in `.claude/commands/` that a subagent reads and follows; its own rules apply while it runs.

## Step 1: Input

Take from `$ARGUMENTS`, in any order, a work item folder (inside the `work-items` path; see `.claude/rules/harness/config.md`), if any, and the change: everything else, exactly as written, empty for the uncommitted changes. Pass the change on unchanged; never decide on your own what it is.

## Step 2: Check

1. Run two new subagents in parallel (see Subagents in `.claude/rules/harness/config.md`): one told to read `.claude/commands/check-clean-code.md` and follow it, with `$ARGUMENTS` standing for the change; the other told to read `.claude/commands/check-risks.md` and follow it, with `$ARGUMENTS` standing for the change and the work item folder, if any.
2. Wait for both, and take each one's report path and findings from its report.
3. If one returns open questions, ask the user them and run that check again with the answers added. If one stops without a report, keep why.

## Step 3: Report

Print, in chat only, each check's findings in its report's order:

```markdown
**Clean code**: <n> findings · <report path>

- <path>:<line> · <principle> (<rule file>): <what is wrong>

**Risks**: <n> findings · <report path>

- <path>:<line> · <bug | security>: <what goes wrong>
```

For a check that stopped without a report, print why in place of its count, path and list.
