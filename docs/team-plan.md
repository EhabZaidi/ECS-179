# Team assignments through December 6

All dates are in 2026. These assignments follow the seven roles in the revised roadmap; handoffs below are the working plan for team review, not claims that teammates have accepted or completed them. Pritul owns design decisions and integration review. Each owner keeps their implementation on a separate branch and opens a PR.

## Individual deliverables

| Owner | By November 25 | By November 28 | By December 1 | By December 3 | December 4–6 |
| --- | --- | --- | --- | --- | --- |
| Pritul | GDD, layout, puzzle specs, narrative and assignment package | Card resources Nov 26; puzzle placement with Ehab/Mehak Nov 27; first-gallery playtest Nov 28 | Second puzzle Nov 30; environmental story with Omar Dec 1 | Final archive Dec 2; ending with Shloak and full route Dec 3 | Blind playtests, report/demo coordination, final submission verification |
| Omar | Visual direction and normal/altered lighting samples | Fire lighting states with visible interaction cues | Tutorial presentation and transformation effects | Archive and ending lighting, clue readability pass | Visual polish; remove unreadable dark areas |
| Shloak | Input action agreement with Mehak; HUD mockup | Inventory reading and placement feedback | Objectives, pause/menu and capture screen | Ending, restart and UI integration | UI tests, export assistance and fixes |
| Ehab | Progression and reality-state interface agreement | Reusable card/exhibit logic, scene swaps, first puzzle | Collector patrol/chase/search and progression | Archive gates, final rewrite, ending logic | Debug critical progression and enemy failures |
| Diego | Graybox floor plan and reusable room connections | R1/R2/R6 assembled with collision handoff | R3/R4/R5 assembled; ambience, footsteps/chase audio | Complete return path and audio transitions | Audio balance, route readability and export checks |
| Akshitha | Prop list, scale conventions and placeholder assets | Museum props and damaged wall variant | Collector model and basic animations | Replace critical placeholders without changing collision anchors | Asset optimization and missing-resource checks |
| Mehak | First-person movement, camera and interaction ray | Collision-safe fire passage and interaction placement | Doors, triggers and checkpoint respawn | Complete-route collision and retry integration | Movement, clipping and spawn fixes |

## Handoffs and acceptance

- **Nov 25:** Pritul provides IDs, gates and dimensions. Ehab and Mehak agree interaction calls; Shloak agrees feedback/UI hooks. Diego and Akshitha agree room anchors and scale. Each member opens a branch with one reviewable contribution.
- **Nov 26:** Pritul hands card text/data to Ehab and Shloak. Card collection must show the same text as the narrative script.
- **Nov 27–28:** Ehab supplies one working rewrite; Diego provides R2 normal/altered blockout; Mehak verifies collision; Omar supplies visual feedback. Pritul and Shloak test without explaining the solution. Gate: a fresh run can complete the first puzzle and retry it without losing progress.
- **Nov 30–Dec 1:** Second gallery and Collector integrated. A player can obtain the key, reach the archive and survive one fair encounter. All must-ship systems work in one branch before art polish.
- **Dec 2–3:** Final rewrite, safe return, ending and restart complete. Pritul leads a full route check. Feature freeze at end of Dec 3; thereafter only fixes and cuts.
- **Dec 4:** First exported build tested outside the editor. Record platform, machine, build commit, failures and owners.
- **Dec 5:** Submission candidate completes fresh start → capture/retry → escape → restart. Freeze release candidate after blocking fixes.
- **Dec 6:** Verify actual course submission requirements and cutoff time, export/report/demo filenames and uploaded artifact. The supplied roadmap specifies the date but no official submission hour or required format.

## Scope cuts

If the first puzzle fails the Nov 28 gate, Pritul and Ehab switch to the reduced layout: one gallery, one final exhibit and escape. If the Collector is unstable on Dec 1, simplify to fixed patrol plus sight chase; cut search sophistication and animation variety, retaining a fair retry loop. If art or audio slips, use clear graybox geometry and simple cues. Never cut the ending, restart or collision checks to retain optional content.

## Collaboration boundaries

Ehab owns shared state; Mehak owns player/door adapters; Shloak owns UI. Pritul supplies content and puzzle configuration through those interfaces. Diego owns room assembly; Akshitha adds assets in agreed subscenes. Avoid editing the same `.tscn` concurrently. Integrate reviewed PRs one at a time, pull main before work, and recheck the full route after shared-state changes. Never force-push main or replace another member's scene to resolve a conflict. Report blockers with the affected gate and smallest reproducing steps.
