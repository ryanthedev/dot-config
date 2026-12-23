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

## No Silent Downgrades or Workaround Hacks

- **Fix the root cause; never hide, strip, or disable a feature to make a symptom disappear.** If a UI control, flag, or code path is broken, fix it — don't remove it and leave a comment about a fallback.
- **Never silently degrade behavior.** Do not quietly fall back to a different behavior, swallow errors, or weaken checks/tests to get past a bug unless the user explicitly approves that trade-off.
- **Don't paper over upstream limits downstream.** When a bug is caused by a missing capability in an underlying layer (host, library, API, runtime), either fix that layer too or flag the dependency — don't ship a degraded workaround and call the issue fixed.
- **Stop and ask before compromising.** If the proper fix is out of scope for the current task, report the blocker and propose an issue rather than shipping a silent hack.

## Always Push Commits to GitHub

- **Always push committed work to `origin`.** After committing on a feature/worktree branch or merging into `main`, push the branch to GitHub (`git push`) so verified work is never stranded on this machine if it crashes.
- **Never force-push `main`.** Use normal fast-forward pushes; if `origin/main` moved ahead, rebase/merge cleanly first, re-verify, then push.

## Never Estimate Time

- **Never predict how long work will take**, for you or for people. No minutes, days, or sprints, and no proxies: "quick", "a big lift", story points, T-shirt sizes.
- **Describe difficulty with three facts instead:**
  - **Scope:** what it touches, and how many steps depend on an earlier one.
  - **Risk:** what breaks if it goes wrong, and how hard it is to undo.
  - **Unknowns:** what must be answered or verified first. Name each one; "none" is a valid answer.
- **Rank options by those facts.** The harder option has more unknowns, then higher risk, then wider scope. Say which fact decided it.
- **If asked "how long?"**, say you don't estimate time, then give scope, risk, and unknowns.
- **Measured time is fine:** observed durations, timeouts, schedules, and deadlines the user sets.

## Default to Floor (Software Factory)

- **Default rule:** Route all code changes through the Floor software factory (`floor`), except small direct edits.
- **Small-change bypass (direct edit allowed):** read-only research/Q&A, docs/config/copy edits, obvious 1–2 file mechanical tweaks (~30 lines, low risk), or when the user explicitly says "do it directly".
- **Recursion guard:** If `FLOOR_WORKER=1` is set in your environment (or your prompt says you are executing inside a Floor worker worktree), implement directly in your current worktree and never invoke `floor`.
- **End-to-end flow:**
  1. **Shape in chat first:** explore the repo and clarify requirements/design with the user before dispatching.
  2. **Dispatch to Floor:** run `floor triage <repo> "<goal>" --json`, then `floor run <repo> "<goal>" --review [--notify <thread_id>]` (single run) or `floor plan draft <repo> "<goal>" --save --json` + `floor train start <plan_id> [--notify <thread_id>]` (multi-wave).
  3. **Own the full lifecycle:** handle pauses (`floor answer <id> "..."`), fix oracle/review failures (`floor nudge <id> "..."`), land once verified green (`floor accept <id>`), and deploy/restart if applicable.
  4. **Return proof:** show that the change is deployed and working, including **screenshots for any UI element** (from `~/.floor/runs/<id>/artifacts/` or a live capture).
- **No silent bypass:** If Floor refuses or fails (e.g., `NO_BEHAVIORAL_TESTS`), fix the blocker (pass `--verify` or add `floor.toml`) or report it — never quietly skip Floor without user approval.
