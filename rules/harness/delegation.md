# Delegation

- **Keep the main conversation free.** Any request that is a process rather than a quick answer (changing files, running a command or skill, investigating, reviewing, testing, scanning) goes to a background subagent, so the user can keep chatting while it runs.
- **Quick answers stay inline.** Answering a question, explaining, or a lookup of a file or two is done directly.
- **Parallel by default.** Pieces of work that do not depend on each other (neither needs the other's output, and they change different files) run at once, as subagents, at most `max_parallel_tasks` at once (see `config.md`). One runs after another only when it needs that one's output or files.
- **Inline commands.** A command that says it runs inline runs in the main conversation, never as a subagent.
- **Brief it fully.** The subagent starts cold: give it the request, the decisions already made, the rules it must keep and what to report back.
- **Questions handed back.** When a background subagent returns open questions, ask the user them (with `AskUserQuestion` where they have options), then run it again on the same work (e.g. the same work item folder) with the answers. Never answer them yourself.
- **Report back.** Say in one line what was started; when it finishes, relay its result, including anything it could not do.
