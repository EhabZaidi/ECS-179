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

1. Open Godot.
2. Import the project.godot file located in prototypes/ui.
3. Open scenes/hud_test.tscn.
4. Run the current scene using F6 or Run Current Scene.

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
| Esc | Pause |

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
| Esc | Clear interaction prompt and feedback |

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

- scenes/hud_test.tscn
  - Independent testing scene.
  - Contains instances of the HUD and inventory.
  - Tests inputs, inventory, puzzle interactions and feedback.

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
  - Stores the highlighted and confirmed description IDs.
  - Returns the selected description ID for placement.

- scripts/hud_test.gd
  - Tests keyboard inputs.
  - Simulates approaching descriptions and exhibits.
  - Handles inventory pausing and mouse visibility.
  - Connects the UI to the test puzzle state.
  - Tests description collection and placement.
  - Updates the inventory and objective when the puzzle state changes.

### Test Data

- test_data/content.json
  - Contains description IDs, titles and narrative text.
  - Used Pritul's narrative prototype.
  - The fire description title uses a regular hyphen in this test copy.
  - Used to dynamically generate the inventory.

- test_data/puzzle_state.gd
  - Used Pritul's narrative prototype.
  - Provides collection, placement and progression logic.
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
- Implemented gameplay pausing while the inventory is open.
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
- Verified that descriptions remain in the inventory after placement.

## HUD Functionality

The HUD provides the player with information during gameplay.

### Crosshair

Displays the center of the player's view to assist with interactions.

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

Successful feedback is displayed in green.

Unsuccessful feedback is displayed in red.

Examples:

- Description collected.
- Exhibit rewritten.
- You already have this description.
- This description belongs to a different exhibit.
- Select a description from your inventory first.
- The fire exhibit has already been rewritten.

Feedback automatically disappears after 5 seconds. Displaying a new message restarts the timer.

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

Descriptions are not removed from the inventory after successful placement.

## Description Data

| Description | Card ID | Matching Exhibit |
| --- | --- | --- |
| The Great Museum Fire - 1987 | fire_1987 | fire_exhibit |
| The Disappearance of the Curator | curator_missing | curator_exhibit |
| The Visitor Who Left | escape_future | final_exhibit |

All three descriptions are included in the narrative data.

The current UI interaction tests cover the fire and curator descriptions and their corresponding exhibits. The final archive puzzle will be tested during later integration.

## Gameplay Pausing

When the inventory is opened:

- Gameplay is paused.
- The mouse cursor becomes visible.
- Gameplay inputs are blocked by the testing script.
- Inventory buttons remain interactive.
- Descriptions can be read and selected.

When the inventory is closed:

- Gameplay resumes.
- The previous mouse mode is restored.
- Gameplay inputs become available again.

The testing scene uses Always process mode so that UI inputs remain available while gameplay is paused.

Actual player movement and mouse capture will need to be tested after integration.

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

These tests were performed manually using hud_test.tscn.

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
- Pause and inventory functionality must be coordinated during integration to prevent conflicting pause states.
- The prototype has been developed using Godot 4.7.2. The final shared Godot version must be confirmed with the team.

## Remaining Development

### Day 6 - November 29

Pause Menu

- Create the pause menu interface.
- Implement resume functionality.
- Implement restart functionality.
- Implement quit functionality.
- Manage mouse visibility.
- Prevent conflicts between the pause menu and inventory.

### Day 7 - November 30

Capture and Ending Screens

- Create the capture screen.
- Implement retry checkpoint functionality.
- Implement restart functionality.
- Create the ending screen.
- Connect screens to gameplay state where available.
- Test screen transitions.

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

Day 5 development completed.

The HUD, inventory, description reading, manual selection, collection feedback, placement feedback and dynamic objective updates are functional within the independent testing prototype.

Pause menu, capture screen, ending screen and production gameplay integration remain pending.

## Development Branch

Shloak/ui-input