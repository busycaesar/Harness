# Never assume

- **Trace everything.** Every statement or decision traces to the requirements or request, the codebase, or an answer from the user.
- **Ask about gaps.** Gaps and ambiguities are asked about, never filled with "reasonable defaults", "common practice" or "probably". Check the codebase first and ask only what it does not answer.
- **Recording skills and commands.** A skill or command that only records facts from the project asks nothing about gaps: it records them as not found.
- **How to ask.** When an answer has a few clear options, ask with the `AskUserQuestion` tool and offer them.
- **When you cannot ask.** Where the user cannot be asked directly (a background subagent, or no `AskUserQuestion` tool), never pick an answer yourself. Save your draft and your run state where a rerun will find them, stop, and return your open questions to your caller: each asks one thing, with its options and the one you recommend and why. A caller that cannot ask either does the same; one that can asks the user and runs the work again with the answers.
- **Delegated choices.** If the user explicitly asks you to use your own judgement ("you decide", "your call", "use your judgement"), pick your most recommended choice and tell them what you chose and why. Where decisions are recorded, record it as a Decision.
