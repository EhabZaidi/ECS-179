# Museum of Tomorrow - UI Prototype

## Description

Godot prototype for the UI and input controls of The Museum of Tomorrow. It allows to develop and test the UI independently before integrating it into the main game.

## Implemented Features

- Input Map for keyboard controls.
- HUD using CanvasLayer and Control nodes.
- Centered crosshair.
- Dynamic interaction prompts.
- Dynamic objective updates.
- Inventory and pause hints.
- Screen-relative positioning using anchors.
- Inventory interface with a darkened background.
- Inventory opening and closing functionality.
- Placeholder descriptions arranged using VBoxContainer.
- Separate testing scene for input, HUD and inventory functionality.

## Controls

| Action | Input Action | Key |
|---|---|---|
| Move forward | move_forward | W |
| Move backward | move_backward | S |
| Move left | move_left | A |
| Move right | move_right | D |
| Interact | interact | E |
| Inventory | inventory | I |
| Pause | pause | Escape |

## Scenes

- hud.tscn: Displays the main HUD.
- inventory.tscn: Displays the inventory interface.
- hud_test.tscn: Combines the HUD and inventory for independent testing.

## Scripts

### hud.gd

Controls the HUD and contains the following functions:

- show_interaction_prompt(): Updates and displays the interaction prompt.
- hide_interaction_prompt(): Hides the interaction prompt.
- update_objective(): Updates the current objective.

### inventory.gd

Controls the inventory interface and contains the following functions:

- open_inventory(): Displays the inventory.
- close_inventory(): Hides the inventory.
- toggle_inventory(): Switches between opening and closing the inventory.

The inventory is hidden when the scene first loads.

### hud_test.gd

Tests all seven input actions, HUD functions and inventory functionality independently of the main game.

## How to Run

1. Open Godot 4.7.2.
2. Import prototypes/ui/project.godot.
3. Press F5 or Run Project to display the normal HUD.
4. Open scenes/hud_test.tscn and select Run Current Scene (F6) to test the HUD and inventory functionality.
5. Press I to open and close the inventory.

## Testing Results - November 25

| Test | Result |
|---|---|
| All seven keyboard inputs | Pass |
| Display interaction prompt | Pass |
| Change interaction prompt | Pass |
| Hide interaction prompt | Pass |
| Update objective | Pass |
| Reset HUD | Pass |
| Single input detection | Pass |
| Viewport resizing | Pass |
| Debugger check | Pass |

## Testing Results - November 26

| Test | Result |
|---|---|
| Inventory hidden at startup | Pass |
| Open inventory | Pass |
| Close inventory | Pass |
| Single inventory input detection | Pass |
| Repeated inventory toggling | Pass |
| Placeholder description layout | Pass |
| Darkened background | Pass |
| Existing HUD and input functionality | Pass |
| Inventory reset on restart | Pass |
| Debugger check | Pass |

## Current Progress

The basic HUD, input controls and inventory interface are implemented and tested independently. The inventory can be opened and closed using the I key within the testing scene.

The inventory currently displays three placeholder descriptions. Actual collected descriptions will be supplied by the shared gameplay logic during integration.

The UI is not yet connected to the player controller or shared gameplay state.

## Next Steps

- Connect the inventory to collected description data.
- Develop the description reading interface.
- Implement placement feedback.
- Develop the pause menu.
- Implement gameplay pausing and mouse handling.
- Integrate the UI with the player controller and game logic.
- Continue gameplay testing.

Developer: Shloak Gehani

Last updated: November 26, 2026