# Museum of Tomorrow - UI Prototype

## Description

This is a Godot prototype for the UI and input controls of The Museum of Tomorrow. It allows us to develop and test the UI independently before integrating it into the main game.

## Implemented Features

- Input Map for keyboard controls.
- HUD using CanvasLayer and Control nodes.
- Centered crosshair.
- Interaction prompt.
- Objective label.
- Inventory and pause hints.
- Screen-relative positioning using anchors.

## Controls

| Action | Key |
|---|---|
| Move forward | W |
| Move backward | S |
| Move left | A |
| Move right | D |
| Interact | E |
| Inventory | I |
| Pause | Escape |

## How to Run

1. Open Godot 4.7.2.
2. Import prototypes/ui/project.godot.
3. Press F5 to run the prototype.

## Current Progress

The basic HUD has been implemented and visually tested. All seven input actions have been configured. The HUD currently displays placeholder text and is not yet connected to the gameplay systems.

## Next Steps

- Coordinate with Mehak to ensure the player controller uses the same input action names defined in the Input Map.
- Implement dynamic interaction prompts.
- Develop inventory and description reading UI.
- Integrate the HUD with the player controller and game logic.
- Test input functionality and gameplay.

Developer: Shloak Gehani

Last updated: November 24, 2026
