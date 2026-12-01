# Reality Manager prototype (Ehab)

Godot 4.7. Reusable system that swaps rooms between normal and altered reality
based on puzzle progress. Puzzle 1 (The Forgotten Fire) works end to end in a grey-box room.

## Autoloads (order matters)
1. `GameState` — `systems/game_state.gd`. Pritul's PuzzleState; the single source of truth.
2. `RealityManager` — `systems/reality_manager.gd`. Applies state to the world.

## How to use it

**Diego / Akshitha — making a room swap**
Add two `RealityVariant` nodes at the same position and put your geometry inside each:
- normal version: `flag = fire_rewritten`, **Active When off**
- altered version: `flag = fire_rewritten`, **Active When on**

Visibility and every `CollisionShape3D` inside are switched automatically, including on
scene load and retry. Add any `NavigationRegion3D` to the group `reality_nav` and it is
rebaked after each change. Flags: `fire_rewritten`, `curator_rewritten`, `final_rewritten`.

**Mehak — interaction**
`Exhibit` and `DescriptionPickup` are `StaticBody3D`s. Every interactable exposes:
- `get_prompt() -> String` — text for the HUD
- `interact(selected_card_id := "") -> String` — performs the action, returns feedback

Call `collider.interact(inventory.get_selected_card_id())` on whatever the ray hits.

**Omar / Diego / Collector — reacting to changes**
`RealityManager.reality_shifted(flag: String, value: bool)` fires exactly once when a flag
flips (true on rewrite, false on restart). Duplicate or wrong actions never fire it.

**Shloak — UI**
`GameState.changed` fires on any change; `GameState.objective()` returns the current
objective text; `GameState.inventory` lists collected card IDs.

## Testing
- `test/fire_room.tscn` (F5): manual harness. 1 = collect, 2 = place, R = restart, E = check passage.
- `test/reality_tests.tscn` (F6): 29 automated checks — wrong/duplicate actions, reload
  mid-run, capture/retry, restart.

Not yet covered (needs integration): a real player walking through the breach,
Collector navigation after rebake, pause.

## Status: mechanic done, puzzle not yet
The fire room is a **test harness**, not the real puzzle. It proves the card → exhibit →
wall-swap mechanic and its edge cases work, driven by keyboard keys in a grey-box room.

Still needed for the real Puzzle 1 (see `docs/puzzle-specs.md`):
- Real R2 room to Pritul's layout with intact/breached wall models (Diego, Akshitha)
- Player discovers, reads and places the card via raycast + inventory (Mehak, Shloak)
- Clue chain: card text and exhibit plaque point to the collapsed wall (Pritul)
- Rewrite caption + objective update on the HUD (Shloak, Ehab)
- Hint ladder (Pritul, Shloak)
- Lighting change on rewrite (Omar)
- Collector patrol starts after the breach (Ehab)
- Blind playtest with someone who doesn't know the solution (Pritul, Shloak)
