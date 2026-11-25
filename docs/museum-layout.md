# Museum layout and progression

## Floor plan

North is up. This is a connectivity plan, not an architectural drawing. Dimensions below are initial graybox targets. Diego and Mehak should test walking clearances before art placement.

```text
                   NORTH
        +-------------------------+
        | R5 CENTRAL ARCHIVE      |
        | final exhibit + escape  |
        | card; safe checkpoint   |
        +-----------+-------------+
                    | G2 keyed door
        +-----------+-------------+       +-------------------+
        | R3 CURATOR GALLERY      |--G3---| R4 HIDDEN OFFICE  |
        | curator card + exhibit  |       | archive key; safe |
        +-----------+-------------+       +-------------------+
                    | G1 breach after fire
        +-----------+-------------+       +-------------------+
        | R2 EAST FIRE GALLERY    |-------| R6 SERVICE LOOP   |
        | fire card + exhibit     |       | sight blockers    |
        | locked east door       |-------| Collector patrol  |
        +-----------+-------------+       +-------------------+
                    | always open
        +-----------+-------------+
        | R1 LOBBY                |
        | player spawn; safe      |
        | exit G4 on SOUTH wall   |
        +-------------------------+
```

G1 is a wall breach beside the permanently locked east gallery door, not the service loop. R6 reconnects only to R2; it cannot bypass G1 or G2. The return route from R5 to R1 remains open after every rewrite. G3 is an initially sealed office doorway, revealed by the curator rewrite.

## Room blockout

Godot convention for the eventual 3D scene: meters, Y up, north toward negative Z. Use local room origins rather than global coordinates until Diego assembles the layout.

| Room | Interior target | Required placement and sightline |
| --- | --- | --- |
| R1 Lobby | 10 × 8 m | Spawn 3 m north of south exit, facing north. Intro placard at eye level. First checkpoint. Exit sign visible from R2 entrance. |
| R2 Fire gallery | 12 × 8 m | Card on a bench 3 m after entrance; exhibit on north wall 3 m before breach. Locked door beside breach. Keep interaction spot outside swap geometry. |
| R3 Curator gallery | 10 × 8 m | Card on west desk, exhibit in center with view of office doorway on east wall. Archive door to north. |
| R4 Office | 5 × 5 m | Key on desk visible from doorway; curator note beside it. Retry anchor clear of desk and door. |
| R5 Archive | 8 × 8 m | Final exhibit on north wall. Escape card on entry-side writing desk, reachable before final rewrite. Safe retry anchor by entrance. |
| R6 Service loop | 3 m wide, about 16 m long | Two R2 connections at least 6 m apart; two opaque corners. Collector initial anchor behind far corner, outside view and at least 8 m away. |

Use 2 m clear doorways, 3 m clear corridors, 3.5 m ceilings and ground-level thresholds. Decorative props must not narrow the critical path below 1.5 m. No jumps, crouch gaps or platforming. Normal and altered fire variants share floor and boundary anchors. The breached wall's collision is removed only after rewrite; rubble collision must leave the full passage clear.

## Gates and flow

R1 → R2 → collect fire card → rewrite fire exhibit → G1 opens → R3 → collect curator card → rewrite curator exhibit → G3 opens → R4 → take key → unlock G2 → R5 → collect escape card → rewrite final exhibit → return through R3/R2/R1 → G4 escape.

Before rewriting, G1 must have no navigable gap. Before key pickup, G2 blocks both interaction and physical passage. R4 cannot be entered through decoration or R6. The final card must not be behind G4. Keep all collectible interaction points reachable from the floor.

## Reduced route

If the first puzzle is not playable by November 28, remove R3/R4 from the release route. Connect G1 to R5; bypass the key requirement explicitly in a separate agreed integration change. Place the escape card inside R5. Keep fire activation, the R6 enemy encounter, the final rewrite and lobby escape. The supplied prototype tests the full three-puzzle route only; do not silently enable a bypass there.
