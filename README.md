<pre>
██╗  ██╗ █████╗ ██████╗ ███╗   ██╗███████╗███████╗███████╗
██║  ██║██╔══██╗██╔══██╗████╗  ██║██╔════╝██╔════╝██╔════╝
███████║███████║██████╔╝██╔██╗ ██║█████╗  ███████╗███████╗
██╔══██║██╔══██║██╔══██╗██║╚██╗██║██╔══╝  ╚════██║╚════██║
██║  ██║██║  ██║██║  ██║██║ ╚████║███████╗███████║███████║
╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═══╝╚══════╝╚══════╝╚══════╝
</pre>

## Description

Harness is a reusable, self-improving [Claude Code](https://claude.com/claude-code) harness: a self-contained set of commands, skills, rules and config that lives entirely under a project's `.claude/` folder.

![Harness architecture](harness.png)

## Features

- **`/improve-harness`** (this repo only): scores the harness commands and skills, learns from similar ones elsewhere and keeps only the changes that raise the score.

## Skills and commands

Run the orchestrator. It runs its sub commands and skills for you; run one of those on its own only to redo or check that part. Commands start only when you type them; the skill `/verify-claims` is also picked up from a plain prompt.

### Onboarding

<table>
<tr><th width="30%">Orchestrator</th><th width="25%">Sub skill/command</th><th width="45%">Description</th></tr>
<tr><td rowspan="4"><code>/scan</code><br>Scans a project for its commands, its own conventions and clean-code practices, its test setup and how it is run locally, and writes them to the project's config and rules.</td><td><code>/scan-commands</code></td><td>Finds the project's install, run, build, test and other commands and stores them in one YAML file.</td></tr>
<tr><td><code>/scan-conventions</code></td><td>Finds the conventions and clean-code practices a project actually follows and writes them as rule files, keeping hand-written rules.</td></tr>
<tr><td><code>/scan-test-setup</code></td><td>Finds how a project's tests map to source files and its coverage threshold, and stores them in one YAML file.</td></tr>
<tr><td><code>/scan-run-steps</code></td><td>Finds how a project is run for development, one route per development way (steps in order, what each starts, ports, readiness checks, env vars) and stores them in one YAML file, each traced to the repository.</td></tr>
<tr><td><code>/onboard</code><br>Maps a project's architecture (files, imports, entry points, tiers) as an interactive HTML map.</td><td><code>/draw-architecture-map</code></td><td>Draws a project's architecture as an interactive HTML map.</td></tr>
<tr><td colspan="2"><code>/draw-runbook</code></td><td>Draws the project's recorded run steps as an interactive HTML runbook; records them first with <code>/scan-run-steps</code> if they are missing.</td></tr>
</table>

### Development

<table>
<tr><th width="30%">Orchestrator</th><th width="25%">Sub skill/command</th><th width="45%">Description</th></tr>
<tr><td rowspan="10"><code>/dev</code><br>Takes requirements all the way to implemented, tested, checked and verified changes: write-spec, then write-plan and before images side by side, then the code (implement-requirements) and its tests (write-test-plan, update-tests) side by side, then test-changes, a requirements check whose gaps are fixed automatically, a clean-code and risks check in fresh contexts, one round of the fixes you pick (code and tests side by side), a last test pass and after images, ending in a verification report of what each requirement looks like before and after, and what you must check by hand. Records each step in the work item folder, so it can resume, run in the background (handing its questions back to you) and report its state with <code>/dev status</code>.</td><td><code>/write-spec</code></td><td>Turns requirements into a complete, unambiguous specification, asking about every gap.</td></tr>
<tr><td><code>/write-plan</code></td><td>Researches the codebase and writes a plan of the code change, in file-specific tasks grouped into parallel waves, with each changed signature's callers; a risky plan is red-teamed by a fresh reviewer.</td></tr>
<tr><td><code>/capture-evidence</code></td><td>Captures before and after images of what each acceptance criterion shows (pages, or command output rendered as a page) with Playwright installed outside the project, starting and stopping the app itself, and writes a verification report: images per criterion, numbered manual steps for what an image cannot show.</td></tr>
<tr><td><code>/implement-requirements</code></td><td>Changes the project's code files, never its tests, until every requirement, finding or failing test given is proven met against a new verification checklist; each run is an independent request.</td></tr>
<tr><td><code>/write-test-plan</code></td><td>Plans the tests from the requirements alone: new cases, and which existing tests stay, change or go, each traced to a requirement and planned to meet the coverage threshold.</td></tr>
<tr><td><code>/update-tests</code></td><td>Writes, changes and deletes tests exactly as a test plan says, in the project's style, without reading the code under test.</td></tr>
<tr><td><code>/test-changes</code></td><td>Tests the uncommitted changes end to end: runs the related tests, gets the code fixed until every test the change broke passes (or, with <code>no-fix</code>, reports them), and meets the coverage threshold by planning and writing the tests the under-covered requirements lack.</td></tr>
<tr><td><code>/check-requirements</code></td><td>Checks the change against its spec and plan: per requirement, the code that meets it and the test that covers it, scope creep and plan tasks not done; writes a report, never edits.</td></tr>
<tr><td><code>/check-clean-code</code></td><td>Checks code (a diff file, the uncommitted changes by default, the staged changes, a branch against its base, a pull request, paths or the whole codebase) against the clean-code rules and writes a Markdown report (with <code>no-report</code>, prints the findings instead); never edits code.</td></tr>
<tr><td><code>/check-risks</code></td><td>Reads a change (a diff file, the uncommitted changes by default, the staged changes, a branch against its base, a pull request or paths) for likely bugs and security holes, each quoting the exact line it is about; writes a report, never edits.</td></tr>
<tr><td><code>/implement-requirements</code><br>Changes the project's code files, never its tests, until every requirement, finding or failing test given is proven met against a new verification checklist; each run is an independent request.</td><td><code>/write-checklist</code></td><td>Writes a verification checklist for requirements, each item with an automated proof.</td></tr>
</table>

### Testing

<table>
<tr><th width="30%">Orchestrator</th><th width="25%">Sub skill/command</th><th width="45%">Description</th></tr>
<tr><td rowspan="4"><code>/test</code><br>Adds tests for changes made by hand: infer-requirements has you confirm what the changes are meant to do, then the tests are planned from that, written, run and triaged, and the coverage threshold met; failures the code causes are reported, never fixed.</td><td><code>/infer-requirements</code></td><td>Works out what the uncommitted changes are meant to do, as requirements with acceptance criteria and the changed public units, and asks you until you confirm them.</td></tr>
<tr><td><code>/write-test-plan</code></td><td>Plans the tests from the requirements alone: new cases, and which existing tests stay, change or go, each traced to a requirement and planned to meet the coverage threshold.</td></tr>
<tr><td><code>/update-tests</code></td><td>Writes, changes and deletes tests exactly as a test plan says, in the project's style, without reading the code under test.</td></tr>
<tr><td><code>/test-changes</code></td><td>Tests the uncommitted changes end to end: runs the related tests, gets the code fixed until every test the change broke passes (or, with <code>no-fix</code>, reports them), and meets the coverage threshold by planning and writing the tests the under-covered requirements lack.</td></tr>
<tr><td rowspan="2"><code>/test-changes</code><br>Tests the uncommitted changes end to end: runs the related tests, gets the code fixed until every test the change broke passes (or, with <code>no-fix</code>, reports them), and meets the coverage threshold by planning and writing the tests the under-covered requirements lack. When needed, it also runs <code>/triage-test-failures</code> on failures, <code>/implement-requirements</code> to fix the code, and <code>/write-test-plan</code> and <code>/update-tests</code> for coverage gaps.</td><td><code>/run-tests</code></td><td>Runs the tests related to the uncommitted changes, or the full suite, and reports which pass and which fail.</td></tr>
<tr><td><code>/check-coverage</code></td><td>Measures coverage against the project's threshold and reports what the change leaves uncovered.</td></tr>
<tr><td colspan="2"><code>/triage-test-failures</code></td><td>Sorts failing tests into already failing and changed by this change, checking each against the original code.</td></tr>
</table>

### Code review

<table>
<tr><th width="30%">Orchestrator</th><th width="25%">Sub skill/command</th><th width="45%">Description</th></tr>
<tr><td rowspan="2"><code>/review-changes</code><br>Reviews a change (a diff file, the uncommitted changes by default, the staged changes, a branch against its base, a pull request or paths) with a clean-code check and a risks check run side by side in fresh contexts, and lists their findings together in chat, each with its <code>path:line</code>; never edits code or comments on a pull request.</td><td><code>/check-clean-code</code></td><td>Checks code (a diff file, the uncommitted changes by default, the staged changes, a branch against its base, a pull request, paths or the whole codebase) against the clean-code rules and writes a Markdown report (with <code>no-report</code>, prints the findings instead); never edits code.</td></tr>
<tr><td><code>/check-risks</code></td><td>Reads a change (a diff file, the uncommitted changes by default, the staged changes, a branch against its base, a pull request or paths) for likely bugs and security holes, each quoting the exact line it is about; writes a report, never edits.</td></tr>
<tr><td colspan="2"><code>/check-requirements</code></td><td>Checks the change against its spec and plan: per requirement, the code that meets it and the test that covers it, scope creep and plan tasks not done; writes a report, never edits.</td></tr>
<tr><td colspan="2"><code>/verify-claims</code></td><td>Verifies claims about code rigorously with multiple agents and evidence-backed answers.</td></tr>
</table>

### Version control

<table>
<tr><th width="30%">Skill/command</th><th width="70%">Description</th></tr>
<tr><td><code>/commit</code></td><td>Suggests one commit message for the staged files; never runs git.</td></tr>
<tr><td><code>/commits</code></td><td>Groups unstaged changes into logical commits and outputs the commands to run; never runs them.</td></tr>
</table>

### Monitoring

<table>
<tr><th width="30%">Skill/command</th><th width="70%">Description</th></tr>
<tr><td><code>/monitor</code></td><td>Starts a local, read-only dashboard of the project's live Claude Code sessions and subagents.</td></tr>
</table>

### Communication

<table>
<tr><th width="30%">Skill/command</th><th width="70%">Description</th></tr>
<tr><td><code>/explain</code></td><td>Explains a question, topic, file, diff, commit, branch or work item for PMs, stakeholders and non-technical leaders: simple words, technical terms kept and defined, concise; answers in chat only.</td></tr>
<tr><td><code>/asap</code></td><td>Answers anything immediately, for use mid-meeting: the answer in one sentence plus at most two points, in the same simple words with technical terms kept; never stops to ask and marks what it could not verify; answers in chat only.</td></tr>
</table>

## How to run the project?

From the root of the project that should get the harness, run:

```bash
curl -fsSL https://raw.githubusercontent.com/busycaesar/Harness/Master/install.sh | bash
```

This installs the harness into the project's `.claude/` folder. Run it again to update the harness to its latest version. Files in `.claude/config/` and `.claude/rules/project/` are never overwritten, so your project's settings and rules survive updates. The installer lists the files it installed in `.claude/.harness-manifest`; on an update, it deletes those a newer version no longer ships, and never touches any other file. It also adds an empty `.mcp.json` to the project root, where Claude Code reads the project's MCP servers, for the servers the commands and skills reach outside systems through; an existing `.mcp.json` is never overwritten and never deleted. It refuses to run inside the Harness repository itself.

Then open Claude Code in that project. Every command and skill above runs as a slash command.

## Author

[Dev J. Shah](https://github.com/busycaesar)
