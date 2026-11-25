# Puzzle specifications

## Common interaction contract

Use card IDs `fire_1987`, `curator_missing`, `escape_future`; exhibit IDs `fire_exhibit`, `curator_exhibit`, `final_exhibit`. Cards are readable immediately after collection and remain readable after placement. The key ID is `archive_key`. Use exact IDs in code; player-facing names come from narrative content.

Only the matching card can rewrite an exhibit. Validate prerequisites before changing any state. Wrong, missing or out-of-order actions return explanatory text, make no change and never remove inventory. Persist successful changes for session retry. Each interaction must be repeatable without granting duplicate rewards.

## Puzzle 1 The Forgotten Fire

- **Entry:** Player reaches R2 from the lobby. G1 is solid, east gallery door locked; Collector dormant.
- **Question:** How can a description of an old disaster create a route past a locked door?
- **Clue:** Fire card on the entrance bench mentions the eastern wall collapsing. The nearby exhibit socket names The Great Museum Fire.
- **Action:** Collect `fire_1987`, read it, place on `fire_exhibit`.
- **Result:** Set `fire_rewritten`; replace the intact wall with the breached variant and update collision/navigation. Caption: “The eastern wall remembers the fire.” Objective becomes “Find the curator's record.” Activate Collector patrol only when the route is ready.
- **Checkpoint:** R1 lobby, with fire card and altered wall retained. This keeps retry outside the active encounter.
- **Hint ladder:** “The door is locked. Look for a record of this gallery.” → “The fire description mentions a collapsed wall.” → “Place The Great Museum Fire on the fire exhibit.” Hints available on demand, no timer or score penalty.
- **Accept:** Before placement G1 blocks passage; after placement player can walk through without jumping. Duplicate placement does nothing. Wrong card leaves wall and inventory unchanged. Retry preserves breach and offers a safe route back.

## Puzzle 2 The Missing Curator

- **Entry:** `fire_rewritten` is true; R3 reachable. Archive door G2 locked and office G3 sealed.
- **Question:** Where would the vanished curator have left the archive key?
- **Clue:** `curator_missing` on the west desk places the curator in a private office. Matching exhibit faces the blank office wall.
- **Action:** Collect and place card on `curator_exhibit`; enter revealed R4, take `archive_key`; use archive door.
- **Result:** Set `curator_rewritten` to reveal G3. Key pickup separately sets `has_archive_key`. Archive door opens only with key. The Collector searches the gallery after the rewrite but cannot enter R4/R5.
- **Checkpoint:** R4 after rewrite and again after key pickup. Key is visible from the doorway; it cannot be consumed or dropped.
- **Hint ladder:** “The archive needs a key. Read the curator's record.” → “His office should be beside this gallery.” → “Rewrite the curator exhibit, then check the office desk.”
- **Accept:** Office unreachable before rewrite, reachable afterward. Rewrite alone does not grant key or unlock archive. Key pickup before rewrite rejected. Archive entry without key rejected. Retry after pickup retains key and office. Repeated pickup grants no duplicate.

## Puzzle 3 The Museum of Tomorrow

- **Entry:** Player enters R5 with key; set `archive_entered`. A prewritten plaque predicts the visitor's disappearance.
- **Question:** Can a different description change an event that has not happened yet?
- **Clue:** Curator's note says the museum obeys the latest description. Escape card is on the entry-side desk, outside every locked area.
- **Action:** Read prediction, collect `escape_future`, place it on `final_exhibit`.
- **Result:** Set `final_rewritten`; G4 unlocks, Collector deactivates, exit signage lights. Objective: “Return to the lobby and leave.” No free-text input or branching answer.
- **Checkpoint:** R5 with final rewrite retained. Return route remains open and safe.
- **Hint ladder:** “This exhibit describes you, but it is not the only account.” → “Read the alternate description on the writing desk.” → “Place The Visitor Who Left on your exhibit, then return to the lobby exit.”
- **Accept:** Final placement before archive entry rejected. Fire/curator cards cannot solve final exhibit. Rewrite unlocks exit but does not trigger victory. Exit before rewrite rejected. Exit after rewrite triggers one ending. Restart restores every initial gate and item.

## Session state and integration events

The prototype's `PuzzleState` exposes `collect_card`, `place_card`, `take_key`, `enter_archive`, `exit_museum`, `capture`, `retry` and `restart`. Methods return feedback text and emit `changed`; scene adapters inspect state and redraw. Its `checkpoint` names lobby, office or archive. It stores no coordinates or Godot scene references, so Ehab can map those anchors to the final rooms.

Successful placements are committed checkpoints. Capture blocks all gameplay actions until Retry or Restart. Retry clears capture and leaves progress intact. In the 3D implementation, Mehak must also restore the physical player to the checkpoint and reset enemy pursuit. The text prototype does not simulate movement, geometry, enemy detection or key-door animation.
