---
description: Show how each acceptance criterion of a spec is verified, with images only. In `before` mode, captures the views the criteria tagged `Verify: image` name, on the original code; in `after` mode, captures the same views on the changed code and judges each criterion proven or not proven. Criteria an image cannot show get numbered manual steps for the user. Writes `verification.md` and its images in the work item folder. Starts and stops the app itself; installs its browser tool (Playwright) outside the project.
argument-hint: "before|after <spec path> <work item folder> [starting diff file]"
disable-model-invocation: true
metadata:
  model-tier: Mid
---

# Capture evidence

Write how each acceptance criterion in a spec is verified: before and after images where an image can show it, manual steps for the user where it cannot. Evidence is images only: no video, no logs.

Writes only `verification.md` and the `verification/` folder in the work item folder. Changes no project file. Installs nothing into the project and touches none of its manifests.

Follow the never-assume rule in `.claude/rules/harness/never-assume.md`. A view that cannot be reached, an app that does not start, or a capture that fails never fails the run: the criterion becomes manual, with the reason.

## Step 1: Input

Take from `$ARGUMENTS`, in any order:

- **Mode** (required): `before` or `after`. With neither, say so and stop.
- **A spec** (required): its acceptance criteria, each tagged `Verify: image at <width>x<height>, …` (one or more sizes, comma-separated) or `Verify: manual`. A criterion with no tag is manual, with why. With no spec, or one that cannot be read, say so and stop.
- **A work item folder** (required), per `.claude/rules/harness/work-items.md`.
- **A starting diff**: a file holding the starting diff (see `.claude/rules/harness/temp-and-git.md`). The original code is `HEAD` plus that diff; without one, it is `HEAD`.

In `after` mode, read the folder's `verification.md`, if any, for the route, the views and the before images.

## Step 2: Plan the views

For each image criterion, work out its view from the spec (its Given and When, and the decisions on logins, test data and services) and the codebase: what to open or run, the actions that reach the Given state, the When actions, and each size from its tag. In `after` mode, reuse the view `verification.md` records, with every When action.

- **UI**: a page of the running app, and the actions (log in, fill, click) that reach the state.
- **Not UI** (command line, API, data): the command or request whose output shows the result. Never run one the spec or codebase shows changes project files or an outside system; that criterion is manual.

`before` mode takes the When actions too, as far as the original code offers them, so the image shows the old behaviour. Where a control or command the When names does not exist yet, stop there, capture the state reached, and record in the view which actions the original code lacks.

When the expected result looks the same as the Given state or a fresh load (a value that must not change, a reset to the default), also capture the Given state just before the When actions, in both modes, so the images show what the actions did.

What the spec and codebase leave open about reaching a view is a question for the user. A criterion whose result an image cannot show (timing, background jobs, emails, other systems, feel) is manual, whatever its tag.

## Step 3: Get the browser tool

Only when an image criterion is left. This step and Step 4 need nothing from each other: run this one in a subagent (see `.claude/rules/harness/config.md`) while you do Step 4, and wait for both before Step 5. The tool is Playwright for Node, kept in the `browser-tool` folder (see `.claude/rules/harness/config.md`; `<browser-tool>` below is its absolute path), never in the project. If `<browser-tool>/node_modules/.bin/playwright` is missing, install it with: `mkdir -p <browser-tool> && cd <browser-tool> && npm init -y && npm install playwright`. Then run `cd <browser-tool> && npx playwright install chromium`: it keeps the browser in Playwright's shared default cache and downloads it only when a matching one is not already there.

No Playwright run sets `PLAYWRIGHT_BROWSERS_PATH`. If it cannot be installed or a browser cannot launch, every image criterion becomes manual, with the error; go to Step 6.

## Step 4: Code and app

1. **Code to run**, for every capture. `before` mode runs the original code. Build the starting diff of the project as it is now: if it matches the given starting diff (none given: the project has no uncommitted changes), use the project. Otherwise build a copy of the original code: a new temporary folder (see `.claude/rules/harness/temp-and-git.md`), `git archive HEAD` extracted into it, the starting diff applied with `git apply` inside it, and the installed dependency folders and local config files (such as git-ignored env files) linked in from the project, never reinstalled. `after` mode runs the project as it is.
2. **Route**, from here on only when an image criterion needs the app running. Read the `run-steps` path. If the file does not exist, read `.claude/commands/scan-run-steps.md` and follow it, with `$ARGUMENTS` empty, then continue. Use the route `verification.md` records; else the only route; else the one the spec settles; else ask the user which.
3. **Start.** Note `git status --porcelain`. Check that every port the route claims is free; if one is in use, check again after 10 seconds. If it is still in use, the app cannot start: never stop a process this run did not start. Otherwise run the route's steps in order, from each step's `cwd` (inside the copy when there is one; there, skip steps that install dependencies). Run each `service` in the background in its own process group, its output to a temporary log, and wait for its `gate` or `verify`, else its port, before the next step, up to 3 minutes. Record the process group of every step started, each retry included, as soon as it starts.
4. If a port stays in use, or a step fails or never comes up, the criteria that need the app become manual, with the port and what holds it, or the step and the last lines of its log.

## Step 5: Capture

Images go in `<work item folder>/verification/`, named `<ID>-<mode>-<width>x<height>.png` (e.g. `R1.AC1-before-1280x800.png`), and a Given state `<ID>-<mode>-given-<width>x<height>.png`, replacing any of the same name.

- **A page with no actions:** `<browser-tool>/node_modules/.bin/playwright screenshot --viewport-size=<width>,<height> --full-page <url> <png>`.
- **A page with actions:** a Node script in a temporary folder that loads Playwright from the tool folder (`createRequire('<browser-tool>/package.json')('playwright')`), opens the page at the size, takes the actions, waits for the state the criterion names, saves a full-page screenshot and closes the browser in a `finally`.
- **Output, not a page:** run the command or request against the code Step 4 chose, write a plain HTML page in a temporary folder holding the command and its output, escaped, in monospace, and capture that page.

Open each image and check it shows the view, not a blank page or a failed capture; in `before` mode, a view the change has yet to add may rightly show its absence. Retry a failed or wrong capture once; then the criterion becomes manual, with what went wrong.

In `after` mode, judge each criterion from its after images, with its Given images where it has them: `proven` when they show its observable result, else `not proven`, with what they show instead.

## Step 6: Clean up

Stop every process group Step 4 recorded, and anything they started (containers included), until no browser this run launched is left running. A port the route claims that was free in Step 4 and is still in use is held by this run: stop the process holding it when its working folder is inside the project or the copy; otherwise report it. Remove the copy and every temporary file. Confirm `git status --porcelain` matches what Step 4 noted; list any file that changed.

## Step 7: Write the report

Write `verification.md` in the work item folder from `.claude/assets/capture-evidence/verification-template.md`, one section per acceptance criterion in spec order. `before` mode writes it new, every image result `pending`; `after` mode keeps the before images and fills in the after ones. Each manual criterion gets numbered steps the user can follow (starting the app by the route, reaching the state, the action) and the expected result, from the spec and the codebase.

## Step 8: Report

Print only: the report's path; the counts of proven, not proven, pending and manual; each criterion not proven, with what its after image shows; each criterion that became manual, with why; any project file the run changed; and the user's answers.
