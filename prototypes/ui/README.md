# Museum of Tomorrow - UI Prototype

## Description

Godot prototype for the UI and input controls of The Museum of Tomorrow. It allows the team to develop and test the UI independently before integrating it into the main game.

## Implemented Features

- Input Map for keyboard controls.
- HUD using CanvasLayer and Control nodes.
- Centered crosshair.
- Dynamic interaction prompts.
- Dynamic objective updates.
- Inventory and pause hints.
- Screen-relative positioning using anchors.
- Inventory opening and closing functionality.
- Dynamic inventory contents based on collected description IDs.
- Empty inventory handling.
- Narrative content loaded from JSON.
- Description selection and reading interface.
- Back to Inventory button.
- Consistent button borders, hover and pressed styles.
- Prototype gameplay pause and resume functionality.
- Mouse mode saving and restoration.
- Gameplay input blocking while inventory or reading interface is open.
- Separate testing scene for independent UI testing.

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
| Select description | Button press | Left mouse click |

## Scenes

- hud.tscn: Displays the main HUD.
- inventory.tscn: Contains the inventory and description reading interfaces.
- hud_test.tscn: Combines the HUD and inventory for independent testing.

## Scripts

### hud.gd

Controls the HUD and contains the following functions:

- show_interaction_prompt(): Updates and displays the interaction prompt.
- hide_interaction_prompt(): Hides the interaction prompt.
- update_objective(): Updates the current objective.

### inventory.gd

Controls the inventory and reading interfaces and contains the following functions:

- open_inventory(): Displays the inventory.
- close_inventory(): Hides the inventory and resets the panel visibility.
- toggle_inventory(): Switches between opening and closing the inventory.
- update_inventory(): Displays descriptions matching the collected card IDs.
- read_description(): Displays the selected description's title and narrative text.
- back_to_inventory(): Returns from the reading interface to the inventory.
- is_inventory_open(): Checks whether the inventory interface is open.

The inventory UI does not store permanent gameplay progression. Collected description IDs and narrative content are supplied externally.

### hud_test.gd

Tests all seven input actions, HUD functions, dynamic inventory contents and description reading functionality.

It also handles scene-tree pausing, mouse mode restoration and gameplay test input blocking while the inventory is open.

## Narrative Content

The narrative content is based on Pritul's narrative prototype and is stored locally in test_data/content.json for independent testing.

| Card ID | Description |
|---|---|
| fire_1987 | The Great Museum Fire - 1987 |
| curator_missing | The Disappearance of the Curator |
| escape_future | The Visitor Who Left |

The original card IDs and narrative descriptions are preserved. The fire description title uses a regular hyphen instead of an em dash in this testing copy.

The final game should use the team's shared narrative content and gameplay state.

## How to Run

1. Open Godot 4.7.2.
2. Import prototypes/ui/project.godot.
3. Press F5 or Run Project to display the normal HUD.
4. Open scenes/hud_test.tscn and select Run Current Scene (F6) to test all UI functionality.
5. Press I to open the inventory.
6. Click a description to read it.
7. Click Back to Inventory to return to the description list.
8. Press I to close the interface and resume gameplay.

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

## Testing Results - November 27

| Test | Result |
|---|---|
| Dynamic inventory contents | Pass |
| Empty inventory | Pass |
| Multiple descriptions | Pass |
| Correct description selection | Pass |
| Narrative text wrapping | Pass |
| Back to Inventory button | Pass |
| Button borders and interaction styles | Pass |
| Close inventory while reading | Pass |
| Reopen inventory after reading | Pass |
| Gameplay test input blocking | Pass |
| Resume gameplay test inputs | Pass |
| Debugger check | Pass |


## Current Progress

The basic HUD, input controls, dynamic inventory and description reading interfaces are implemented and tested independently.

The inventory displays descriptions based on supplied card IDs. Players can select a description, read its narrative text and return to the inventory.

Scene-tree pausing and mouse mode management are implemented in the testing script. Actual player movement, Collector freezing and captured mouse restoration still require integration testing.

The UI is not yet connected to the shared gameplay state or player controller.

## Next Steps

- Implement placement feedback for correct and incorrect descriptions.
- Connect inventory updates to shared gameplay state.
- Connect objectives to shared puzzle progression.
- Develop the pause menu.
- Develop the capture and retry interface.
- Develop the ending and restart interface.
- Integrate UI components into the main game.
- Test gameplay pausing and mouse restoration in the assembled game.
- Continue gameplay and exported build testing.

Developer: Shloak Gehani