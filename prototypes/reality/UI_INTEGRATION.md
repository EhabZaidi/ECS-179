# UI Integration - The Museum of Tomorrow

## Overview

The UI has been integrated into the reality prototype using Ehab's shared GameState and Pritul's narrative content.
The original UI prototype remains unchanged in prototypes/ui.

## Completed Features

- HUD, crosshair and dynamic objectives
- Interaction prompts and feedback
- Inventory, description reading and selection
- Pause and resume
- Capture screen and checkpoint retry
- Ending screen
- Restart and quit
- Gameplay input blocking while menus are open

## Setup

Instantiate scenes/game_ui.tscn inside the main gameplay scene.

GameUI uses Always process mode so that menu inputs remain available while gameplay is paused.

The UI automatically reads inventory, objectives and progression from GameState.

Input actions:
- I: Inventory
- Escape: Pause/resume

## Player Integration

The following functions are available through GameUI:

- get_selected_card_id()
- show_interaction_prompt(prompt)
- hide_interaction_prompt()
- show_feedback(message, success)
- is_menu_open()

The player controller can pass the selected description to an interactable using:

```gdscript
collider.interact(game_ui.get_selected_card_id())
```

The player controller should handle raycast detection, interaction distance and whether an interaction succeeds. The result can then be displayed through the UI.

## Retry and Restart

GameUI provides two signals:

- retry_world_requested(checkpoint)
- restart_world_requested

The UI handles logical progression through GameState.

The gameplay controller needs to connect these signals to physical player respawning, Collector reset and world reset where necessary.

These operations should finish before gameplay resumes. The current controller expects synchronous signal handlers.

## Testing

Open test/ui_integration_test.tscn and press F6.

| Key | Action |
| --- | --- |
| 1 | Collect fire description |
| 2 | Place selected description |
| E | Check passage collision |
| C | Simulate Collector capture |
| X | Complete remaining logical progression and test ending |
| I | Inventory |
| Escape | Pause/resume |

The integration test uses Ehab's existing fire room, pickup, exhibit, RealityManager and GameState.

The fire puzzle was manually tested with actual gameplay objects, including collection, inventory selection, exhibit placement and passage collision changes.

Capture, retry, ending and restart were also tested using the shared GameState.

The remaining puzzles are simulated logically for ending screen testing.

These testing inputs are separate from the production UI controller.

## Remaining Integration

- Connect the player controller and raycast interactions.
- Connect physical checkpoint respawning and world reset.
- Test actual Collector encounters.
- Coordinate the hint system and final visual styling.
- Test the complete museum and exported build.

Ehab's original gameplay scripts, narrative content and testing scenes have not been modified.

## Development

Branch: Shloak/ui-integration