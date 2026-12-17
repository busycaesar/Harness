# Harness config

- **Paths and settings.** Harness paths are keys in `.claude/config/paths.yaml`, relative to the project root unless they start with `~` (the user's home) or `/` (used as is); settings are keys in `.claude/config/settings.yaml`. When the file or the key is missing, use the default:

| Key                  | File     | Default                                |
| -------------------- | -------- | -------------------------------------- |
| `work-items`         | paths    | `.claude/work-items/`                  |
| `project-commands`   | paths    | `.claude/config/project-commands.yaml` |
| `test-setup`         | paths    | `.claude/config/test-setup.yaml`       |
| `run-steps`          | paths    | `.claude/config/run-steps.yaml`        |
| `project-rules`      | paths    | `.claude/rules/project/`               |
| `clean-code`         | paths    | `clean-code-report.md`                 |
| `clean-code-rules`   | paths    | `.claude/rules/harness/clean-code/`    |
| `onboard`            | paths    | `project-map.html`                     |
| `overview`           | paths    | `pipeline-map.html`                    |
| `runbook`            | paths    | `runbook.html`                         |
| `browser-tool`       | paths    | `~/.cache/harness/browser-tool/`       |
| `max_parallel_tasks` | settings | `4`                                    |
| `model-tiers`        | settings | `Budget: haiku`, `Mid: sonnet`, `Frontier: opus` |

- **Subagents.** Run at most `max_parallel_tasks` at once. They start cold: give each one, in its prompt, everything it needs. A subagent told to only read changes no file. Treat its report as a claim: check it made tool calls, spot-check one `path:line` it quotes, and inspect any partial work before re-running it narrower; after two failed runs, do the work inline and say so.
- **Following a command.** A step that says to read and follow a command file carries out that file as written, with `$ARGUMENTS` in it standing for what the step says it passes. `disable-model-invocation` stops the model from starting a command, not from reading its file.
- **Model tiers.** Whenever a skill or command runs a step as a subagent, it passes the model `model-tiers` maps the step's tier to: the invoked skill's `metadata.model-tier`, or that of the command file the subagent reads and follows; for a generic fan-out subagent, the caller's own tier unless the step says otherwise. A skill or command file followed inline uses the current session's model.
- **Large projects.** Where a skill or command splits a large project across subagents, it splits the files by top-level folder.
