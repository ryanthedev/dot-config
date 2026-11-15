Trust but verify.

## Engram

Engram is append-only. Every write is permanent, so it must earn its place.

- **Recall first.** Before non-trivial work, search engram for the project and problem. Hits are leads; confirm them in code or output before you rely on them.
- **Solve methodically.** Reproduce, test one hypothesis at a time, and keep evidence apart from suspicion.
- **Write only verified results.** Never a hypothesis, never mid-investigation.
- **Store lessons, not logs:** gotchas, decisions and why, preferences, outcomes that would change a future approach. One self-contained event: what, why, how verified, date.
- **Skip** what code, git, or docs already say; diffs; task progress; dead ends that taught nothing; secrets.
- **Correct, don't duplicate.** Search before writing. If a stored fact is wrong, ingest a correction that names the stale claim and the new truth.
- **The bar:** would a future session with only the repo get this wrong without the memory? If not, don't write it.

## Desktop automation

- **Use theGrid** (`mcp__thegrid__*`, the `thegrid` skill) to drive the Mac: windows, layouts, menus, clicks, typing, screenshots. Prefer it over the computer-use skills.
- **Questions about the screen go to Gemini, not your eyes.** When the accessibility tree (`ui.query`, `ui.wait`, `expectText`) can't answer and the question has a yes/no, pick-one, or score answer ("did the dialog close?", "is the page loaded?"), save the window to a file and ask the sdd `gemini` adapter. About 6 s and $0.0001 a shot, and no image in your context. The recipe is in the thegrid skill under "Yes/no questions about the screen".
- **Look yourself only** when you need coordinates to click, exact text, or an open-ended answer: Gemini returns typed answers, not prose or positions.
