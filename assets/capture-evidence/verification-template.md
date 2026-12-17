# Verification

Spec: {spec path} · Route: {route, or none} · Before: {HEAD short SHA}{ + starting diff} · After: {YYYY-MM-DD, or pending}

## Summary

Proven: {n} · Not proven: {n} · Pending: {n} · Manual: {n}

## {R1.AC1} — {the criterion, quoted from the spec}

Verify: image · Result: {proven | not proven | pending}
View: {what is opened or run, the actions that reach the state; in `before` mode, any the original code lacks}

| Size     | Before                                              | After                                             |
| -------- | --------------------------------------------------- | ------------------------------------------------- |
| {1280x800} given | ![before given]({verification/R1.AC1-before-given-1280x800.png}) | ![after given]({verification/R1.AC1-after-given-1280x800.png}) |
| {1280x800} | ![before]({verification/R1.AC1-before-1280x800.png}) | ![after]({verification/R1.AC1-after-1280x800.png}) |

{The "given" row only when the Given state was captured. In `before` mode, each After cell is `pending`.}

{One line: what the images prove; when not proven, what the after image shows instead; in `before` mode, what the before image shows.}

## {R1.AC2} — {the criterion, quoted from the spec}

Verify: manual · Why: {why an image cannot show it, or why it could not be captured}

1. {A step the user takes: start the app, reach the state, act.}
2. {…}

Expected: {the observable result the user should see}.
