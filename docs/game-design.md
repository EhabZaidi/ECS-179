# The Museum of Tomorrow game design

## Experience and scope

A visitor trapped after closing discovers that exhibit descriptions change the museum's reality. The player rewrites two historical exhibits, discovers an exhibit predicting their own disappearance, and replaces that prediction to escape the Collector. Target duration is 10–15 minutes on a first playthrough; use observed playtests to revise this estimate.

The core loop is observe an obstacle, find a description, read it, place it on the matching exhibit, inspect the altered environment, then progress. Changes are authored scene swaps, not generated geometry or free-text interpretation.

The target route has The Forgotten Fire, The Missing Curator and The Museum of Tomorrow archive finale. Must ship: movement, interaction, collection and placement, one visible reality change, one Collector encounter, readable objectives, death/retry, escape and restart. The second gallery may be cut at the November 28 checkpoint. Keep a small final exhibit and ending even in the reduced route. Exclude combat, procedural generation, water simulation, free-text rewriting and multiple endings.

## Player rules

| Action | Proposed desktop control | Rule |
| --- | --- | --- |
| Move and look | WASD and mouse | Walking speed 3 m/s; no jump required |
| Sprint | Shift | 4.5 m/s; no stamina system in MVP |
| Interact | E | Nearest visible eligible object within 2 m; never through walls |
| Inventory and descriptions | Tab | Show collected cards and full text; pause danger while reading |
| Pause and release mouse | Escape | Pause AI and player input; Resume and Restart available |

Shloak and Mehak own the final input mapping. The text prototype uses buttons rather than these 3D controls. No action requires precise timing or color recognition. Display text at a readable size and supplement every audio clue with text or an obvious visual change.

Descriptions are permanent inventory entries with stable IDs. A card can only affect its named exhibit. Wrong placement shows a contextual message and consumes nothing. Correct placement is permanent and cannot be undone. Repeated placement has no additional effects. The archive key is also retained. There is no capacity limit, dropping, random inventory loss or manual code entry.

## Reality changes and feedback

Each successful rewrite updates progression first, then applies the matching geometry, collision, navigation, lighting and objective. Treat the visuals as a projection of progression state so loading or retrying can reconstruct them. Keep the player outside moving collision during a swap; interaction sockets are placed before the affected threshold. Use a brief light pulse and caption, never a mandatory strobe. Enemy navigation resumes only after the changed route is ready.

The normal east door stays locked after the fire rewrite; a breached wall becomes the traversable route. The curator rewrite reveals an office doorway. The final rewrite unlocks the exit. Gate collision and visual state must agree.

## Collector contract

| State | Entry and behavior | Exit |
| --- | --- | --- |
| Dormant | Before the fire rewrite; no active enemy | Fire rewrite activates patrol |
| Patrol | Walk 2 m/s along the gallery loop; never spawn in view or within 8 m of player | Unblocked sight within 10 m and a forward 90-degree cone for 0.5 s starts chase |
| Chase | Move 3.8 m/s toward player; show text warning and play chase cue | Contact within 0.8 m causes capture; lost sight for 3 s starts search |
| Search | Visit last seen point for 6 s | Reacquire player to chase, otherwise patrol |

These are starting values for Ehab's implementation and Pritul's playtests. Walls block sight. Sprint is faster than chase so a correct route remains escapable. Reading/pause suspends detection and movement. Lobby, revealed office and archive are safe spaces: Collector does not enter or detect through their boundaries. Place obstacles to break sight on the gallery loop. After retry, reposition the Collector outside the safe room and give 3 s protection. Do not let it camp the only exit. Final rewrite ends the threat and makes the return route safe.

## Checkpoints and completion

Checkpoint on each successful rewrite, on key pickup and on archive entry. Retry restores the latest checkpoint with its inventory and changed world; reposition the player at the associated safe anchor. No disk save is required for the short MVP. The prototype keeps session state in memory, so closing it resets the run.

Capture shows Retry and Restart. Retry preserves committed progress; Restart clears all inventory, gates and enemy activation. A final rewrite alone is not victory: the player must reach the lobby exit. Crossing the unlocked exit shows the ending, stops input/AI, and offers Restart and Quit.
