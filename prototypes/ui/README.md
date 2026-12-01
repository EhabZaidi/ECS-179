# The Museum of Tomorrow - UI Prototype

## Overview

This prototype was developed to build and test the UI and input functionality independently before integrating it into the main game.

It includes the HUD, inventory, description reading and selection, interaction feedback, pause menu, capture screen and ending screen. It also uses Pritul's existing puzzle state to test the complete gameplay progression.

## How to Run

1. Open Godot and import `prototypes/ui/project.godot`.
2. Open `scenes/hud_test.tscn`.
3. Press F6 to run the current scene.

Use F6 instead of F5, as the main scene only displays the HUD.

Developed using Godot 4.7.2.

## Controls

### Intended Gameplay Controls

| Key | Action |
| --- | --- |
| W, A, S, D | Movement |
| E | Interact |
| I | Open/close inventory |
| Esc | Pause/resume |

### Prototype Testing Controls

| Key | Action |
| --- | --- |
| A | Approach fire description |
| D | Approach fire exhibit |
| Q | Approach curator description |
| W | Approach curator exhibit |
| S | Move away from current object |
| C | Simulate Collector capture |
| K | Collect archive key |
| L | Enter archive |
| F | Approach final description |
| G | Approach final exhibit |
| X | Attempt to escape |

Press E after approaching a description or exhibit to interact with it.

The additional testing controls are not intended for the final game.

## Project Structure

| Scene | Script | Purpose |
| --- | --- | --- |
| hud.tscn | hud.gd | Crosshair, objectives, interaction prompts and feedback |
| inventory.tscn | inventory.gd | Inventory, reading and description selection |
| pause_menu.tscn | pause_menu.gd | Pause, resume, restart and quit |
| capture_screen.tscn | capture_screen.gd | Capture, checkpoint retry, restart and quit |
| ending_screen.tscn | ending_screen.gd | Ending narrative, restart and quit |
| hud_test.tscn | hud_test.gd | Testing controller for all UI features |

The `test_data` folder contains Pritul's narrative content and puzzle state, which are used to test gameplay progression.

## Development Progress

### Day 1 - November 24
- Created the HUD and configured keyboard inputs.

### Day 2 - November 25
- Implemented dynamic objectives and interaction prompts.
- Created the HUD testing scene.

### Day 3 - November 26
- Created the inventory interface.
- Implemented inventory opening and closing.

### Day 4 - November 27
- Implemented dynamic inventory and description reading.
- Added gameplay pausing and mouse visibility while reading.

### Day 5 - November 28
- Connected the UI to Pritul's puzzle state.
- Implemented collection and placement feedback.
- Added manual description selection.
- Tested correct, incorrect and repeated placements.

### Day 6 - November 29
- Created the pause menu.
- Implemented resume, restart and quit functionality.
- Prevented conflicts between inventory and pause menu.
- Passed all 12 manual functionality tests.

### Day 7 - November 30
- Created the capture and ending screens.
- Implemented checkpoint retry using the existing puzzle state.
- Connected both screens to gameplay progression.
- Added testing controls for the final puzzle and escape.
- Tested the complete logical gameplay progression.
- Reviewed compatibility with Ehab's GameState and interactable objects.

## UI Functionality

### HUD

Displays the crosshair, current objective and interaction prompts.

Successful interactions display green feedback, while unsuccessful interactions display red feedback. Messages disappear after 5 seconds.

### Inventory

Collected descriptions are displayed automatically when the puzzle state changes.

Players can click a description title to read it or use the Pick button followed by Select to Place Exhibit to confirm their selection.

Descriptions remain in the inventory after successful placement.

### Pause Menu

Press Escape to pause gameplay. Players can resume, restart or quit.

### Capture Screen

Appears automatically when the Collector captures the player.

Retrying retains collected descriptions and committed puzzle progress. Restarting clears all progress.

### Ending Screen

Appears automatically after successfully escaping the museum and displays Pritul's original ending narrative.

Players can restart or quit the game.

All menus pause gameplay, display the mouse cursor and block conflicting gameplay inputs.

## Testing the Complete Game

1. Press A, then E to collect the fire description.
2. Open inventory and select the fire description.
3. Close inventory, then press D and E to rewrite the fire exhibit.
4. Press C to simulate capture and test Retry Checkpoint.
5. Press Q and E to collect the curator description.
6. Select the curator description in the inventory.
7. Press W and E to rewrite the curator exhibit.
8. Press K to collect the archive key.
9. Press L to enter the archive.
10. Press C to test retrying from the archive checkpoint.
11. Press F and E to collect the final description.
12. Select the final description in the inventory.
13. Press G and E to rewrite the final exhibit.
14. Press X to escape and display the ending screen.

Restarting should return the player to the initial objective with an empty inventory.

## Integration

Ehab's reality-manager branch was reviewed on November 30 at commit `2f70470`.

His GameState autoload uses the same progression logic as Pritul's puzzle state, making the existing UI compatible at the interface level.

### Main UI Functions

HUD:
- `show_interaction_prompt(prompt)`
- `hide_interaction_prompt()`
- `update_objective(objective)`
- `show_feedback(message, success)`
- `hide_feedback()`

Inventory:
- `open_inventory()`
- `close_inventory()`
- `is_inventory_open()`
- `update_inventory(collected_ids, cards)`
- `get_selected_card_id()`

### Menu Signals

| Screen | Signals |
| --- | --- |
| Pause menu | resume_requested, restart_requested, quit_requested |
| Capture screen | retry_requested, restart_requested, quit_requested |
| Ending screen | restart_requested, quit_requested |

The menu scripts handle the interface and emit signals. The gameplay controller is responsible for performing the requested actions.

### Canvas Layers

| UI | Layer |
| --- | --- |
| HUD | 1 |
| Inventory | 2 |
| Pause menu | 3 |
| Capture screen | 4 |
| Ending screen | 5 |

### Integration Approach

- Use GameState as the shared source of gameplay progression.
- Connect inventory and objective updates to GameState.changed.
- Pass the selected description ID to Exhibit.interact().
- Display feedback returned by gameplay interactions.
- Use GameState.captured and GameState.escaped to display the appropriate screens.
- Connect retry and restart signals to the gameplay system.
- Keep prototype testing inputs out of the final game.

## Current Status

All planned major UI features have been implemented and manually tested within the independent prototype.

The full logical puzzle progression, inventory, selection, pause menu, capture, retry, ending and restart functionality are working.

Remaining tasks:
- Integration with the main gameplay project.
- Actual 3D checkpoint respawning and world reset.
- Player input and Collector integration testing.
- Final ending screen quit and runtime verification.
- Final visual polish.
- Exported build testing.

## Next Steps

December 1:
- Integrate available gameplay systems.
- Test UI functionality alongside gameplay.
- Fix remaining issues and document the handoff.

December 4-6:
- Assist with final gameplay testing, export verification and submission.

## Development Branch

`Shloak/ui-input`