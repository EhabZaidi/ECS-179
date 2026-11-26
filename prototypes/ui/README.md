# Museum of Tomorrow - UI Prototype

## Description

Godot prototype for the UI and input controls of The Museum of Tomorrow. It allows us to develop and test the UI independently before integrating it into the main game.

## Implemented Features

- Input Map for keyboard controls.
- HUD using CanvasLayer and Control nodes.
- Centered crosshair.
- Dynamic interaction prompts.
- Dynamic objective updates.
- Inventory and pause hints.
- Screen-relative positioning using anchors.
- Separate testing scene for input and HUD functionality.

## Controls

| Action        | Input Action  | Key    |
| ------------- | ------------- | ------ |
| Move forward  | move_forward  | W      |
| Move backward | move_backward | S      |
| Move left     | move_left     | A      |
| Move right    | move_right    | D      |
| Interact      | interact      | E      |
| Inventory     | inventory     | I      |
| Pause         | pause         | Escape |

## Scripts

### hud.gd

Controls the HUD and contains the following functions:

- show_interaction_prompt(): Updates and displays the interaction prompt.
- hide_interaction_prompt(): Hides the interaction prompt.
- update_objective(): Updates the current objective.

### hud_test.gd

Tests all seven input actions and the HUD functions independently of the main game.

## How to Run

1. Open Godot 4.7.2.
2. Import prototypes/ui/project.godot.
3. Press F5 to run the normal HUD.
4. Open scenes/hud_test.tscn and press F6 to run the testing scene.

## Testing Results - November 25

| Test                       | Result |
| -------------------------- | ------ |
| All seven keyboard inputs  | Pass   |
| Display interaction prompt | Pass   |
| Change interaction prompt  | Pass   |
| Hide interaction prompt    | Pass   |
| Update objective           | Pass   |
| Reset HUD                  | Pass   |
| Single input detection     | Pass   |
| Viewport resizing          | Pass   |
| Debugger check             | Pass   |

All tests were performed manually in Godot on an Apple M1 MacBook Air.

The testing scene uses temporary keyboard-triggered events to test the HUD. These are not actual gameplay behaviours.

## Current Progress

The basic HUD and input controls are implemented and tested. The interaction prompts and objectives can now be updated through GDScript functions. The HUD is not yet connected to the player controller or shared gameplay logic.

## Next Steps

- Develop inventory and description reading UI.
- Implement placement feedback.
- Integrate the HUD with the player controller and game logic.
- Continue gameplay testing.

Developer: Shloak Gehani

Last updated: November 25, 2026

