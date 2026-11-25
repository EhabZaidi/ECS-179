# Integration and release testing

## What is implemented

The isolated Godot 4.5.1 starter under `prototypes/narrative` contains plain content data, a progression state object, an interactive button-based walkthrough and automated state tests. It implements the full three-puzzle route, matching-card validation, permanent inventory, checkpoint labels, capture/retry and restart. It has no external assets or plugins.

This is a design validation harness. Movement, room meshes, collision swaps, navigation, Collector AI, audio, actual teleport-to-checkpoint and export configuration remain team implementation work. The root repository remains free of a competing main Godot project. The original README heading and description are preserved.

## Integrating into the team game

1. Agree the final Godot version before copying scripts. The starter is pinned to Godot 4.5.1 for reproducible validation, not a mandate for teammates.
2. Reuse `content.json` IDs and text, or convert them to the team's existing Resource format. Validate that all three IDs survive conversion.
3. Ehab adapts `PuzzleState` to the shared progression system; do not add a second independent source of truth. Scene adapters call the state only after checking distance, visibility and room access.
4. Connect state changes to doors, altered scenes and HUD. Read all state once when loading a room; do not rely only on past signals. Fire and curator rewrites must update collision and navigation as well as visuals.
5. Mehak maps `lobby`, `office` and `archive` checkpoint names to clear safe spawn markers. Retry restores position and ends pursuit. Shloak freezes gameplay while reading/pause screens are open.
6. Run automated tests, then the physical checks below in the assembled project and exported build. The text walkthrough cannot prove any spatial or AI behavior.

## Manual acceptance matrix

| Check | Expected result |
| --- | --- |
| Fresh run | Exit and archive locked; office absent; wall intact; Collector dormant |
| Collect and reread every card | Exact narrative text; no duplicate inventory; reading pauses threat |
| Wrong and repeated placements | Feedback, no state corruption, no disappearing cards |
| Fire rewrite | Visible breach, passable collision, updated navigation, fair enemy spawn |
| Curator rewrite and key | Office opens; key reachable; archive stays locked until pickup |
| Occluded/out-of-range interaction | Cannot collect or rewrite through walls or from more than 2 m |
| Collector sight and escape | Walls block sight; player can break pursuit on loop; no safe-room entry |
| Capture before/after each checkpoint | Safe respawn, prior changes and key retained, pursuit reset |
| Final rewrite | Exit opens; Collector stops; return path stays traversable |
| Exit and restart | Ending once; Restart restores all initial gates, items and AI |
| Pause/read/resume | No capture while paused; no stuck mouse or input on resume |
| Export on target machine | Starts without editor, resources present, complete route and restart work |

Record actual test results with build commit, platform, tester, steps and pass/fail. For a blind puzzle test, ask a teammate unfamiliar with the layout to play without guidance; record time to first card, wrong placements and where they asked for help. Fix unclear clues before adding new lore. No completed 3D playtests or exported-build results are claimed by this package.

## Starter validation results

Validated with Godot 4.5.1 on macOS during preparation of this package:

- 44 automated progression/content checks passed with zero failures.
- Main walkthrough scene started and exited in headless mode without script/resource errors.
- Rendered walkthrough inspected at 1100 × 820; controls and status text are visible.
- Relative documentation links and card/intro/ending consistency checked.

Run the automated suite using the command in the prototype README. These checks cover the starter only; the manual acceptance matrix remains required after 3D integration.
