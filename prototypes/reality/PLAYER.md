# Player, doors, triggers and checkpoints (Mehak)

## Controls
WASD move · Shift sprint · Mouse look · E interact · I inventory · Esc pause.
Click the window to grab the mouse again.

## Files
| File | What it does |
| --- | --- |
| `player/player.tscn` | First-person player. Walk 3 m/s, sprint 4.5 m/s, 2 m interaction ray that stops at walls |
| `world/archive_key.gd` | Key on the office desk → `GameState.take_key()` |
| `world/archive_door.gd` | G2 archive door, opens with the key → `GameState.enter_archive()` |
| `world/exit_door.gd` | G4 lobby exit, opens after the final rewrite |
| `world/exit_trigger.gd` | Walking through the open exit ends the game |
| `world/trigger_zone.gd` | Reusable area trigger with `player_entered` / `player_exited` and `player_inside` |
| `world/checkpoint.gd` | Spawn marker named `lobby`, `office` or `archive` |
| `world/checkpoint_manager.gd` | Moves the player on Retry / Restart |

## The real game: `game.tscn` (main scene, press F5)
Diego's map (`map/world.tscn`, moved here from `prototypes/map`) plus the player, UI,
checkpoints, safe zones, key, doors, exit, the 3 cards and 3 exhibits, the Collector with
its patrol route through R2 and R6, and Omar's RealityVisuals.

Changes made to the map when it was moved:
- R5 archive now has collision (the player used to fall through).
- The plain fire wall is replaced by `G1_FireWall_Intact` / `G1_FireWall_Breached`
  (RealityVariant on `fire_rewritten`): solid before, 2 m burned gap after.
- `G3_OfficeWall_Sealed` (RealityVariant on `curator_rewritten`) seals the office until the
  curator rewrite.

## Putting the player in a level
1. Instance `player/player.tscn` and `scenes/game_ui.tscn`.
2. On Player, set **Game UI Path** to the GameUI node.
3. Add three `Marker3D`s with `world/checkpoint.gd` (names `lobby`, `office`, `archive`).
   The blue arrow is the direction the player faces.
4. Add a `Node` with `world/checkpoint_manager.gd`; set Player Path and Game UI Path.

Anything the player can use needs `get_prompt()` and `interact(selected_card_id)` on a
physics body. `Exhibit` and `DescriptionPickup` already have both.

## For the Collector (Ehab)
- Safe rooms are `TriggerZone`s in the group `safe_zone`; check `zone.player_inside`.
- On contact call `GameState.capture()`.
- Join the group `respawn_listener` and add `func on_player_respawned(checkpoint: String)`
  to reset yourself on Retry/Restart.

## Testing
- `test/game_tests.tscn` (F6): 37 automated checks on the real map: walls block before each
  puzzle and open after, the full route, all checkpoints, exit, restart, and the Collector
  waking up, patrolling the whole loop, catching the player and resetting on retry.
- `test/player_test.tscn` (F6): playable grey-box museum with the full route. C = fake capture.
- `test/player_tests.tscn` (F6): 31 automated checks that drive the real player through
  the route (movement, walls, reach, all three puzzles, doors, exit, retry, restart).
  Headless: `godot --headless --path . res://test/player_tests.tscn`
