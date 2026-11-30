# The Museum of Tomorrow - UI Prototype

## Overview

This is the independent UI and input testing prototype for The Museum of Tomorrow. The purpose of this prototype is to develop and test the game's HUD, inventory, description reading, description selection, interaction feedback and menu interfaces before integrating them into the main game.

## Responsibilities

- HUD development
- Input configuration and testing
- Inventory interface
- Description reading and selection
- Collection and placement feedback
- Objective display
- Pause and resume functionality
- Capture and retry screens
- Ending and restart screens
- Gameplay and UI testing
- Integration with the main game

## Running the Prototype

1. Open Godot
2. Import the project.godot file located in prototypes/ui
3. Open scenes/hud_test.tscn
4. Run the current scene using F6 or Run Current Scene

Running the project normally using F5 only displays the HUD scene. The hud_test scene is required to test the complete UI functionality.

## Input Controls

| Key | Action |
| --- | --- |
| W | Move forward |
| A | Move left |
| S | Move backward |
| D | Move right |
| E | Interact |
| I | Open or close inventory |
| Esc | Pause or resume |

These are the intended gameplay controls. Movement and interaction with actual 3D objects will be handled by the main game.

## Test Controls

The following controls are used in hud_test.tscn to simulate gameplay interactions.

| Key | Test Action |
| --- | --- |
| W | Approach the curator exhibit |
| A | Approach the fire description |
| S | Move away from the current object |
| D | Approach the fire exhibit |
| Q | Approach the curator description |
| E | Collect or place a description |
| I | Open or close inventory |
| Esc | Open pause menu, resume gameplay or close inventory |

Q is a testing-only input and is not intended as a final gameplay control.

## Project Structure

### Scenes

- scenes/hud.tscn
  - Main gameplay HUD.
  - Crosshair, interaction prompt and objective.
  - Inventory and pause hints.
  - Feedback label and timer.

- scenes/inventory.tscn
  - Inventory interface.
  - Dynamic description list.
  - Description reading panel.
  - Description selection buttons.
  - Back to Inventory button.

- scenes/pause_menu.tscn
  - Pause menu interface
  - Full screen black background
  - Centered pause panel
  - Resume, Restart and Quit Game buttons
  - Escape key resume hint
  - Uses Always process mode

- scenes/hud_test.tscn
  - Independent testing scene.
  - Contains instances of the HUD, inventory and pause menu.
  - Tests inputs, inventory, puzzle interactions and feedback.
  - Tests gameplay pausing, restarting and quitting

### Scripts

- scripts/hud.gd
  - Displays and hides interaction prompts.
  - Updates the current objective.
  - Displays successful and unsuccessful feedback.
  - Hides feedback after the timer finishes.

- scripts/inventory.gd
  - Opens and closes the inventory.
  - Dynamically displays collected descriptions.
  - Creates description rows and selection buttons.
  - Displays the contents of descriptions.
  - Stores highlighted and confirmed description IDs.
  - Returns the selected description ID for placement.

- scripts/pause_menu.gd
  - Opens and closes the pause menu.
  - Connects the menu buttons to their functions.
  - Emits signals for resume, restart and quit requests.
  - Keeps the menu interface independent of gameplay logic.

- scripts/hud_test.gd
  - Tests keyboard inputs.
  - Simulates approaching descriptions and exhibits.
  - Handles inventory and pause menu functionality.
  - Manages gameplay pausing and mouse visibility.
  - Prevents conflicts between menus.
  - Connects the UI to the test puzzle state.
  - Tests description collection and placement.
  - Updates the inventory and objective when puzzle state changes.
  - Handles restart and quit requests.

### Test Data

- test_data/content.json
  - Contains description IDs, titles and narrative text.
  - Uses Pritul's narrative prototype.
  - The fire description title uses a regular hyphen in this test copy.
  - Used to dynamically generate the inventory.

- test_data/puzzle_state.gd
  - Uses Pritul's narrative prototype.
  - Provides collection, placement and progression logic.
  - Provides existing restart and retry functionality
  - Used for testing the UI against existing puzzle logic.
  - Not intended to be a separate production gameplay system.

## Development Progress

### Day 1 - November 24

Initial HUD and Input Controls

- Created the independent Godot UI prototype.
- Created the main HUD scene.
- Added a crosshair.
- Added an interaction prompt.
- Added an objective label.
- Added inventory and pause control hints.
- Configured keyboard input actions.
- Created the UI development branch.

### Day 2 - November 25

Dynamic HUD and Input Testing

- Created the HUD testing scene.
- Implemented dynamic interaction prompts.
- Implemented functions to show and hide prompts.
- Implemented dynamic objective updates.
- Tested movement and interaction inputs.
- Verified HUD functionality independently of the main game.

### Day 3 - November 26

Inventory Interface

- Created the inventory scene.
- Added the inventory background and panel.
- Created the description list.
- Implemented inventory opening and closing.
- Implemented inventory toggling using I.
- Connected the inventory to the HUD testing scene.
- Tested inventory visibility and input functionality.

### Day 4 - November 27

Dynamic Inventory and Description Reading

- Loaded description data from content.json.
- Dynamically generated buttons for collected descriptions.
- Added an empty inventory message.
- Created the description reading panel.
- Displayed description titles and full narrative text.
- Implemented the Back to Inventory button.
- Styled description buttons.
- Implemented gameplay pausing while inventory is open.
- Implemented mouse visibility and restoration.
- Prevented gameplay inputs while reading descriptions.
- Tested inventory navigation and description reading.

### Day 5 - November 28

Collection, Selection and Placement Feedback

- Added the FeedbackLabel to the HUD.
- Added the FeedbackTimer.
- Implemented green feedback for successful interactions.
- Implemented red feedback for unsuccessful interactions.
- Implemented automatic feedback removal after 5 seconds.
- Configured the timer to restart when new feedback appears.
- Connected the UI to Pritul's existing puzzle state.
- Replaced hardcoded interaction outcomes with puzzle state results.
- Implemented dynamic inventory updates after collection.
- Implemented dynamic objective updates after successful placement.
- Added Pick buttons beside collected descriptions.
- Implemented single-description highlighting using ButtonGroup.
- Added the Select to Place Exhibit button.
- Separated reading from description selection.
- Implemented confirmed description selection.
- Connected selected descriptions to exhibit placement.
- Tested switching between multiple descriptions.
- Tested correct and incorrect description placements.
- Verified that descriptions remain in inventory after placement.

### Day 6 - November 29

Pause Menu, Resume, Restart and Quit

- Created the pause menu scene.
- Added a full-screen black background and centered panel.
- Added the Game Paused title.
- Added Resume, Restart and Quit Game buttons.
- Added the Escape key resume hint.
- Configured the pause menu to use CanvasLayer 3.
- Configured Always process mode for the pause menu.
- Created the pause_menu.gd script.
- Implemented pause menu visibility functions.
- Implemented custom signals for menu requests.
- Instantiated the pause menu inside hud_test.tscn.
- Connected pause menu signals to hud_test.gd.
- Implemented opening the pause menu using Escape.
- Implemented resuming using Escape or the Resume button.
- Implemented restarting using Pritul's existing puzzle state.
- Implemented quitting the running game.
- Implemented mouse visibility and restoration for the pause menu.
- Separated inventory opening and closing into functions.
- Prevented inventory and pause menu conflicts.
- Prevented gameplay inputs while the pause menu is open.
- Implemented closing inventory using Escape.
- Verified that resuming retains puzzle progress.
- Verified that restarting resets inventory and objectives.
- Completed manual pause menu functionality testing.

## HUD Functionality

The HUD provides the player with information during gameplay

### Crosshair

Displays the center of the player's view to assist with interactions

### Interaction Prompt

Displays the available interaction when the player approaches an interactive object.

Examples:

- [E] Inspect Exhibit
- [E] Collect Description
- [E] Place Description

### Objective

Displays the player's current objective.

The testing scene retrieves the objective directly from the puzzle state and updates it whenever the state changes.

### Feedback

Displays the result of a player's interaction.
Successful feedback is displayed in green
Unsuccessful feedback is displayed in red

Examples:

- Description collected.
- Exhibit rewritten.
- You already have this description.
- This description belongs to a different exhibit.
- Select a description from your inventory first.
- The fire exhibit has already been rewritten.

Feedback automatically disappears after 5 seconds. Displaying a new message restarts the timer.

Opening the pause menu clears any currently displayed feedback

## Inventory Functionality

The inventory displays descriptions that the player has collected.

The inventory is initially empty and updates whenever a description is collected.

### Reading a Description

1. Press I to open the inventory.
2. Click the title of a collected description.
3. Read the description in the reading panel.
4. Click Back to Inventory to return to the inventory list.

Reading a description does not select it for placement.

### Selecting a Description

1. Press I to open the inventory.
2. Click Pick beside the desired description.
3. Click Select to Place Exhibit to confirm the selection.
4. Press I to return to gameplay.

Only one description can be highlighted at a time.

Highlighting another description does not change the confirmed description until the selection button is pressed.

The confirmed description remains selected when the inventory is closed and reopened.

### Placing a Description

1. Confirm a description in the inventory.
2. Close the inventory.
3. Approach an exhibit.
4. Press E to attempt placement.
5. Receive successful or unsuccessful feedback.

The player can select different descriptions and attempt different combinations.

The puzzle state determines whether the selected description matches the exhibit.

Descriptions are not removed from inventory after successful placement.

## Description Data

| Description | Card ID | Matching Exhibit |
| --- | --- | --- |
| The Great Museum Fire - 1987 | fire_1987 | fire_exhibit |
| The Disappearance of the Curator | curator_missing | curator_exhibit |
| The Visitor Who Left | escape_future | final_exhibit |

All three descriptions are included in the narrative data.

The current UI interaction tests cover the fire and curator descriptions and their corresponding exhibits. The final archive puzzle will be tested during later development and integration.

## Pause Menu Functionality

The pause menu allows the player to temporarily stop gameplay, resume gameplay, restart the game or quit.

The pause menu is hidden when the game starts.

### Opening the Pause Menu

Press Escape during normal gameplay.

When the pause menu opens:

- Gameplay is paused.
- The pause menu becomes visible.
- The mouse cursor becomes visible.
- Existing HUD feedback is cleared.
- Movement and interaction inputs are blocked.
- Inventory opening is blocked.
- Pause menu buttons remain interactive.

### Resume

The player can resume gameplay by:

- Clicking the Resume button.
- Pressing Escape again.

When gameplay resumes:

- The pause menu closes.
- Gameplay is unpaused.
- The previous mouse mode is restored.
- Gameplay inputs become available.
- Existing puzzle progression is retained.
- Collected descriptions and selection are retained.

### Restart

Clicking Restart calls the existing restart() function from Pritul's puzzle state.

Restarting:

- Clears collected descriptions.
- Clears highlighted and confirmed description selections.
- Resets puzzle progression.
- Resets the current objective.
- Clears the current interaction target.
- Hides interaction prompts and feedback.
- Closes the inventory and pause menu.
- Resumes gameplay.

The existing puzzle state's changed signal automatically updates the HUD and inventory.

Actual player positioning, world restoration and Collector reset will need to be handled by the main gameplay system.

### Quit Game

Clicking Quit Game calls get_tree().quit().

This closes the running game without closing the Godot editor.

Restart and Quit currently perform their actions immediately without confirmation dialogs.

## Gameplay Pausing and Menu Management

Both the inventory and pause menu use scene-tree pausing.

When either interface is opened:

- The current mouse mode is saved.
- Gameplay is paused.
- The mouse cursor becomes visible.
- Gameplay inputs are blocked by the testing script

When the interface is closed:

- Gameplay resumes.
- The previous mouse mode is restored.

### Menu Input Behaviour

| Current State | Escape | I | Gameplay Inputs |
| --- | --- | --- | --- |
| Normal gameplay | Open pause menu | Open inventory | Enabled |
| Inventory open | Close inventory | Close inventory | Blocked |
| Pause menu open | Resume gameplay | Ignored | Blocked |

The inventory and pause menu cannot be opened simultaneously through the current input handling.

The testing scene uses Always process mode so that UI inputs remain available while gameplay is paused.

The pause menu also uses Always process mode.

Actual player movement, Collector behaviour and captured mouse restoration still require integration testing.

## Integration Functions

### HUD

- show_interaction_prompt(prompt)
- hide_interaction_prompt()
- update_objective(objective)
- show_feedback(message, success)
- hide_feedback()

### Inventory

- open_inventory()
- close_inventory()
- toggle_inventory()
- update_inventory(collected_ids, cards)
- create_description_row(card, selection_group)
- toggle_description(pressed, card_id)
- update_select_button()
- select_description()
- get_selected_card_id()
- read_description(card)
- back_to_inventory()
- is_inventory_open()

The get_selected_card_id() function provides the confirmed description ID to the gameplay interaction system.

The HUD and inventory do not perform puzzle validation themselves. They display information provided by the gameplay system.

### Pause Menu

- open_pause_menu()
- close_pause_menu()
- is_pause_menu_open()
- resume_game()
- restart_game()
- quit_game()

### Pause Menu Signals

- resume_requested
- restart_requested
- quit_requested

The pause menu emits signals instead of directly modifying puzzle progression or controlling the main gameplay system.

The gameplay controller is responsible for responding to these signals.

### Testing Controller

- open_inventory()
- close_inventory()
- pause_game()
- resume_game()
- restart_game()
- quit_game()
- update_ui()
- interact_with_target()
- collect_description(card_id)
- place_description(exhibit_id)

The testing controller works the UI scenes and the existing puzzle state

## Testing Completed

### HUD Testing

- HUD visibility.
- Crosshair visibility.
- Dynamic interaction prompts.
- Interaction prompt removal.
- Dynamic objective updates.
- Keyboard input responses.

### Inventory Testing

- Opening and closing inventory.
- Empty inventory message.
- Dynamic description generation.
- Description reading.
- Back to Inventory functionality.
- Gameplay input blocking while inventory is open.
- Multiple descriptions displayed simultaneously.

### Selection Testing

- Selection button disabled when nothing is highlighted.
- Pick button functionality.
- Single-description highlighting.
- Confirming a description for placement.
- Switching between descriptions.
- Retrieving the confirmed description ID.
- Retaining collected descriptions after placement.

### Collection and Placement Testing

- Successful description collection.
- Duplicate description collection.
- Placement without a selected description.
- Correct description placement.
- Incorrect description placement.
- Repeated exhibit placement.
- Dynamic objective progression.
- Inventory retention after successful placement.
- Green and red feedback messages.
- Automatic feedback removal.

### Pause Menu Testing - November 29

| Test | Result |
| --- | --- |
| Escape opens pause menu | Pass |
| Gameplay inputs blocked while paused | Pass |
| Inventory input blocked while paused | Pass |
| Resume button resumes gameplay | Pass |
| Repeated Escape opening and closing | Pass |
| Escape closes inventory | Pass |
| Description collection and selection | Pass |
| Progress retained after pausing and resuming | Pass |
| Inventory and objective reset after restart | Pass |
| Gameplay inputs restored after restart | Pass |
| Runtime error and warning check | Pass |
| Quit Game closes running game | Pass |

All 12 Day 6 functional tests passed during manual testing.

These tests were performed using hud_test.tscn in the independent UI prototype.

## Integration Notes

- The UI prototype is currently independent of the main game.
- Pritul's puzzle state is reused for testing.
- No separate puzzle validation system has been created.
- The main gameplay system should remain responsible for progression and puzzle validation.
- The inventory should receive collected description IDs from the shared gameplay state.
- Objectives should be retrieved from the shared gameplay state.
- The interaction system should retrieve the selected description using get_selected_card_id().
- Feedback should be displayed using show_feedback().
- Manual description selection is a proposed mechanic requiring team approval.
- The Q input is used only for prototype testing.
- Actual 3D movement, proximity checks and exhibit interactions remain pending.
- Pause menu signals should be connected to the main gameplay controller.
- Actual player respawning and world reset should be handled by the main gameplay system.
- Inventory, pause menu and future capture and ending screens must have coordinated input and pause handling.
- Final visual styling should be coordinated with the team.
- The prototype has been developed using Godot 4.7.2. The final shared Godot version must be confirmed with the team.

## Remaining Development

### Day 7 - November 30

Capture and Ending Screens

- Create the capture screen.
- Implement retry checkpoint functionality.
- Connect restart functionality.
- Create the ending screen.
- Connect screens to gameplay state.
- Coordinate pause, inventory and capture screen behaviour.
- Test screen transitions.
- Test final puzzle and ending progression where possible.
- Update documentation.
- Commit and push changes.

### Day 8 - December 1

Final Integration and Handoff

- Integrate completed UI features with the main game where available.
- Verify input and interaction compatibility.
- Test the complete gameplay and UI workflow where possible.
- Fix remaining UI issues.
- Document integration interfaces.
- Hand off remaining integration dependencies.
- Commit and push final development changes.

## Final Testing

December 4 to 6

- Test the integrated game.
- Check UI and input functionality.
- Verify exported build functionality.
- Report and fix remaining UI issues where possible.
- Assist with final submission verification.

## Current Status

Day 6 development complete

The following features are implemented and tested within the independent UI prototype:

- HUD and input controls
- Dynamic interaction prompts
- Dynamic objectives
- Inventory interface
- Description reading
- Manual description selection
- Collection and placement feedback
- Automatic feedback removal
- Puzzle state testing
- Pause menu
- Resume functionality
- Restart functionality
- Quit functionality
- Inventory and pause menu conflict prevention

Capture screen, retry interface, ending screen and production gameplay integration remain pending

## Development Branch

Shloak/ui-input