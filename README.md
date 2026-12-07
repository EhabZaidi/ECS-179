# ECS-179
Gameplay programming Final


## The Museum of Tomorrow

See the [design and narrative package](docs/README.md) for the December 6, 2026 plan, museum layout, three puzzle specifications, story and team handoffs.

The [standalone Godot narrative prototype](prototypes/narrative/README.md) validates puzzle progression without modifying a shared game project.

## Competency Claims

## Shloak Gehani

**Individual responsibilities:** UI development, input handling, gameplay integration and testing.

### Claim 1

**Competency and level:** Engine Usage at Mastery

**Evidence:**

- [GameUI scene](https://github.com/EhabZaidi/ECS-179/blob/d9e1ff6/prototypes/reality/scenes/game_ui.tscn)
- [UI controller](https://github.com/EhabZaidi/ECS-179/blob/d9e1ff6/prototypes/reality/scripts/ui_controller.gd)
- [Inventory implementation](https://github.com/EhabZaidi/ECS-179/blob/d9e1ff6/prototypes/reality/scripts/inventory.gd)
- [Integration testing scene](https://github.com/EhabZaidi/ECS-179/blob/d9e1ff6/prototypes/reality/test/ui_integration_test.tscn)
- [Integration commit](https://github.com/EhabZaidi/ECS-179/commit/d9e1ff6)
- Screenshots: [02 - Dynamic Inventory](docs/competency-claims/shloak/evidence/02%20-%20Dynamic%20Inventory.webp), [05 - Pause Menu](docs/competency-claims/shloak/evidence/05%20-%20Pause%20Menu.webp), [07 - Ending Screen](docs/competency-claims/shloak/evidence/07%20-%20Ending%20Screen.webp), [08 - Capture Screen](docs/competency-claims/shloak/evidence/08%20-%20Capture%20Screen.webp), [09 - Checkpoint Retry](docs/competency-claims/shloak/evidence/09%20-%20Checkpoint%20Retry.webp).

**Explanation:**

I was responsible for developing and integrating the game's UI. I created five reusable Godot scenes for the HUD, inventory, pause menu, capture screen and ending screen. One of the main technical challenges was allowing the UI to remain functional while stopping gameplay. I used Godot's Always process mode for the UI controller and paused the scene tree when menus were opened. I also stored and restored the previous mouse mode so that players could switch between first person camera controls and menu interactions.

I used separate CanvasLayers to control the display order of the interfaces, ButtonGroup to manage description selection, Timer nodes for temporary feedback and dynamically generated inventory elements using shared JSON data. Instead of creating all the interfaces directly inside the gameplay scene, I combined them into a reusable GameUI scene. This allowed the UI to be developed independently and later instantiated inside my teammate's first-person gameplay environment.

I believe this demonstrates Mastery because I used Godot's scene architecture, processing modes, input handling and node communication together to solve a larger architectural problem rather than using these features individually. The reusable architecture allowed my teammates to integrate the UI without modifying its original implementation.

I personally tested the UI in both the independent prototype and the integrated first person gameplay environment, including inventory selection, successful and unsuccessful interactions, pause, simulated capture, checkpoint retry and the ending screen.

---

### Claim 2

**Competency and level:** Design Patterns at Mastery

**Evidence:**

- [UI controller](https://github.com/EhabZaidi/ECS-179/blob/d9e1ff6/prototypes/reality/scripts/ui_controller.gd)
- [Pause menu implementation](https://github.com/EhabZaidi/ECS-179/blob/d9e1ff6/prototypes/reality/scripts/pause_menu.gd)
- [Capture screen implementation](https://github.com/EhabZaidi/ECS-179/blob/d9e1ff6/prototypes/reality/scripts/capture_screen.gd)
- [Player controller integration by Mehak](https://github.com/EhabZaidi/ECS-179/blob/66b23b0/prototypes/reality/player/player.gd)
- [Checkpoint manager integration by Mehak](https://github.com/EhabZaidi/ECS-179/blob/66b23b0/prototypes/reality/world/checkpoint_manager.gd)
- [UI integration documentation](https://github.com/EhabZaidi/ECS-179/blob/d9e1ff6/prototypes/reality/UI_INTEGRATION.md)
- Screenshots: [04 - Successful Reality Rewrite](docs/competency-claims/shloak/evidence/04%20-%20Successful%20Reality%20Rewrite.webp), [07 - Ending Screen](docs/competency-claims/shloak/evidence/07%20-%20Ending%20Screen.webp), [08 - Capture Screen](docs/competency-claims/shloak/evidence/08%20-%20Capture%20Screen.webp), [09 - Checkpoint Retry](docs/competency-claims/shloak/evidence/09%20-%20Checkpoint%20Retry.webp).

**Explanation:**

I applied the Observer Pattern through Godot's signal system to connect the UI with the shared gameplay state. A challenge during development was that the UI, player controller, puzzle system and Collector AI were being developed by different team members. Directly connecting every UI component to these systems would have created unnecessary dependencies and made integration more difficult.

Instead, my UI controller used the existing GameState.changed signal. Whenever the gameplay state changed, the controller automatically updated the inventory, objectives and relevant screens. This avoided constantly checking gameplay state or maintaining a separate copy of the puzzle progression. I also used custom signals for menu actions. In particular, I introduced retry_world_requested and restart_world_requested so that the UI could request physical respawning without needing to know how the player or checkpoint system was implemented.

Mehak later connected her checkpoint manager to these signals and used my existing public UI functions in her player controller. Ehab's Collector communicates with the UI indirectly through GameState.capture(), which activates the capture screen. An alternative would have been to directly reference the player and Collector inside the UI scripts. Although simpler initially, this would have made the UI more dependent on their implementations. The signal based approach required clearly defined interfaces but allowed each teammate to develop their system separately.

I believe this demonstrates Mastery because the pattern was applied across several interacting systems and supported actual collaborative integration. The main branch I tested retained my original UI scripts without modification while incorporating the player and checkpoint systems. I personally verified the integrated behaviour through successful and incorrect exhibit placements, automatic objective updates, capture, checkpoint retry and the ending screen. The capture test used simulated capture in the player testing environment.

---

### Claim 3

**Competency and level:** Versioning and Team Development at Mastery

**Evidence:**

- [Initial HUD development commit](https://github.com/EhabZaidi/ECS-179/commit/62aebb8)
- [Inventory selection and placement commit](https://github.com/EhabZaidi/ECS-179/commit/bea2174)
- [Capture, retry and ending commit](https://github.com/EhabZaidi/ECS-179/commit/9b3738f)
- [UI prototype - Pull Request #2](https://github.com/EhabZaidi/ECS-179/pull/2)
- [UI integration - Pull Request #4](https://github.com/EhabZaidi/ECS-179/pull/4)
- [UI integration commit](https://github.com/EhabZaidi/ECS-179/commit/d9e1ff6)
- [Integration documentation](https://github.com/EhabZaidi/ECS-179/blob/d9e1ff6/prototypes/reality/UI_INTEGRATION.md)
- [Main branch tested](https://github.com/EhabZaidi/ECS-179/tree/1c75a3e)

**Explanation:**

I used Git and GitHub throughout the project to manage my individual contributions while working alongside six other team members. Since the gameplay systems were initially being developed separately, I created the `Shloak/ui-input` feature branch and developed an independent UI prototype. I divided development into seven smaller milestones and committed each functional improvement separately. After the prototype was merged into main through Pull Request #2, I created a second branch, `Shloak/ui-integration`, from the updated main branch. This allowed me to integrate my UI with Ehab's existing gameplay systems while preserving the original prototype and avoiding interference with his work.

Before committing, I reviewed file changes using `git status`, `git diff` and `git diff --check`. I also compared the copied UI scenes and scripts against their original versions to verify that no unintended changes had been introduced. I submitted the integration work through Pull Request #4, leaving the merge to the team. I created a separate integration document explaining the available functions, signals, testing procedures and remaining dependencies.

Both pull requests were successfully merged. My teammate subsequently connected the player controller and checkpoint manager using the interfaces I documented. During final testing, I fetched the latest team changes and used a detached checkout of main to test the combined systems without modifying the team's branches. I ran the Reality Manager, player and Collector automated test suites. The Collector initially produced inconsistent results, so I investigated the test output and identified a failed safe-room assertion. After further testing, all 28 Collector checks passed. The Reality Manager and player tests also ran successfully.

I believe this demonstrates Mastery because I used version control as a strategy for parallel development, safe integration, traceability, testing and communication rather than simply using Git to store completed code. My approach allowed other team members to integrate their systems with my UI without requiring changes to its original implementation.


### Claim 4

**Competency and level:** Code Standards and Review at Developed

**Evidence:**

- [UI controller](https://github.com/EhabZaidi/ECS-179/blob/d9e1ff6/prototypes/reality/scripts/ui_controller.gd)
- [Inventory implementation](https://github.com/EhabZaidi/ECS-179/blob/d9e1ff6/prototypes/reality/scripts/inventory.gd)
- [Integration testing script](https://github.com/EhabZaidi/ECS-179/blob/d9e1ff6/prototypes/reality/test/ui_integration_test.gd)
- [UI integration documentation](https://github.com/EhabZaidi/ECS-179/blob/d9e1ff6/prototypes/reality/UI_INTEGRATION.md)
- [Pull Request #4 - File changes](https://github.com/EhabZaidi/ECS-179/pull/4/files)
- [Collector regression tests](https://github.com/EhabZaidi/ECS-179/blob/e72983e/prototypes/reality/test/collector_tests.gd)
- [Placement Without Selection](docs/competency-claims/shloak/evidence/03%20-%20Placement%20Without%20Selection.webp)
- [Successful Reality Rewrite](docs/competency-claims/shloak/evidence/04%20-%20Successful%20Reality%20Rewrite.webp)
- [Incorrect Description Placement](docs/competency-claims/shloak/evidence/06%20-%20Incorrect%20Description%20Placement.webp)

**Explanation:**

Throughout development, I focused on keeping my UI implementation readable, organized and maintainable for other team members. I separated the different UI interfaces into their own scenes and scripts instead of placing all functionality inside one large script. I used descriptive variable and function names, consistent `snake_case` naming and comments explaining the purpose of functions.

For example, in the inventory implementation, I separated dynamically creating description rows, reading descriptions, confirming selections and updating the inventory into individual functions. This made the implementation easier to understand and modify. I reviewed my changes before committing and corrected issues discovered during development, including an accidental CanvasLayer override in the pause menu and the incorrect directory location of the UI controller.

I also separated testing code from the reusable UI controller. The integration testing scene uses the existing gameplay objects without modifying their original implementations. I tested normal and unsuccessful interactions, including attempting placement without a selected description, selecting an incorrect description, successful exhibit placement, capture, retry and restart.

After integrating the UI with the other gameplay systems, I ran the existing automated regression tests developed by my teammates to check for potential integration issues. The Reality Manager and player tests ran successfully, and the Collector achieved 28 out of 28 passing checks in its final run.

I documented the available functions and signals so that teammates could use the UI without needing to understand every internal implementation detail.

I believe this demonstrates Developed because I consistently applied coding standards, modular organization, review procedures, regression testing and documentation to a collaborative gameplay project. My evidence primarily demonstrates review of my own contributions and verification of integrated systems rather than leading a formal peer code review process.