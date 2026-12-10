# ECS-179
Gameplay programming Final


## The Museum of Tomorrow

See the [design and narrative package](docs/README.md) for the December 6, 2026 plan, museum layout, three puzzle specifications, story and team handoffs.

The [standalone Godot narrative prototype](prototypes/narrative/README.md) validates puzzle progression without modifying a shared game project.

## Competency Claims

## Shloak Gehani

**Individual responsibilities:** UI development, input handling, gameplay integration and testing.

### Claim 1

**Competency and level:** Design Context at Mastery

**Evidence:**

- [Original game design document](https://github.com/EhabZaidi/ECS-179/blob/1db04a2/docs/game-design.md)
- [Puzzle specifications](https://github.com/EhabZaidi/ECS-179/blob/1db04a2/docs/puzzle-specs.md)
- [UI prototype development and testing documentation](https://github.com/EhabZaidi/ECS-179/blob/9b3738f/prototypes/ui/README.md)
- [Manual description selection and gameplay feedback commit](https://github.com/EhabZaidi/ECS-179/commit/bea2174)
- [Inventory implementation](https://github.com/EhabZaidi/ECS-179/blob/d9e1ff6/prototypes/reality/scripts/inventory.gd)
- [UI controller](https://github.com/EhabZaidi/ECS-179/blob/d9e1ff6/prototypes/reality/scripts/ui_controller.gd)
- [Dynamic Inventory](docs/competency-claims/shloak/evidence/02%20-%20Dynamic%20Inventory.png)
- [Successful Reality Rewrite](docs/competency-claims/shloak/evidence/04%20-%20Successful%20Reality%20Rewrite.png)
- [Incorrect Description Placement](docs/competency-claims/shloak/evidence/06%20-%20Incorrect%20Description%20Placement.png)
- [Checkpoint Retry](docs/competency-claims/shloak/evidence/09%20-%20Checkpoint%20Retry.png)

**Explanation:**

My responsibility was to design and implement the UI and input systems in a way that supported the narrative puzzle solving experience of The Museum of Tomorrow.

From a historical and genre perspective, my manual description selection system follows the style of inventory based adventure games such as The Secret of Monkey Island (1990) where players collect objects and determine how to use them to solve puzzles. I adapted this interaction to a first person puzzle and escape game by using narrative descriptions instead of physical objects. Automatically selecting the correct description would simplify interactions but reduce puzzle difficulty.

From a platform perspective, I designed the interface around PC keyboard and mouse controls. I implemented inventory toggling, mouse visibility and restoration and gameplay pausing so players could transition between first person exploration and menu interactions without any conflicting inputs.

I also considered human centered interactions by separating description reading from selection, providing dynamic objectives and displaying clear text and colour feedback for successful and unsuccessful actions. The checkpoint retry interface reduces unnecessary repetition while also keeping the consequences of being captured.

I personally verified these decisions through manual testing of description selection, correct and incorrect placement, objective progression, inventory retention, simulated capture and checkpoint retry.

I believe this demonstrates Mastery because I connected my implementation decisions to historical gameplay conventions, genre expectations, platform constraints and player needs. I considered alternative interaction approaches and their trade offs, adapted them to the team's game design and verified their functionality in the integrated gameplay environment.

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

---

## Mehak Gulati

**Individual responsibilities:** Player control and movement, interaction system, doors, triggers, checkpoints and integrating the main game scene.

**Collaboration:** Diego built the original museum map, Ehab built GameState, the Reality Manager and the Collector, Shloak built the UI, Omar built the reality visuals and Pritul wrote the design documents. My parts are the files listed under each claim, plus moving Diego's map into the shared project and adding its collision fix and reality walls in [Pull Request #11](https://github.com/EhabZaidi/ECS-179/pull/11).

### Claim 1

**Competency and level:** Debugging and Testing at Mastered

**Evidence:**

- [Player test suite, 31 checks](https://github.com/EhabZaidi/ECS-179/blob/66b23b0/prototypes/reality/test/player_tests.gd)
- [Real-map game test suite, 37 checks](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/test/game_tests.gd)
- [Archive floor and wall collision checks](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/test/game_tests.gd#L39-L44)
- [Fire wall checks before and after the rewrite](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/test/game_tests.gd#L46-L70)
- [Restart checks](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/test/game_tests.gd#L116-L125)
- [Sprint speed check](https://github.com/EhabZaidi/ECS-179/blob/66b23b0/prototypes/reality/test/player_tests.gd#L32-L37)
- [Look away interaction test and fix](https://github.com/EhabZaidi/ECS-179/blob/3aa5dbc/prototypes/reality/test/player_tests.gd#L56-L61)
- [Archive collision fix in the map](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/map/world.tscn#L169-L170)
- [Pull Request #5](https://github.com/EhabZaidi/ECS-179/pull/5), [Pull Request #11](https://github.com/EhabZaidi/ECS-179/pull/11)

**Explanation:**

I developed and tested the first person player controller, interaction system, doors, triggers and checkpoints. I used automated testing to check player movement, collision detection, interaction distance and puzzle progression. The two test suites contain a total of 68 automated checks. The tests drive the real player through the game by pressing the movement and interaction actions rather than calling puzzle functions directly so they test what a player would actually experience.

I found two collision problems by running the player through the real museum map in automated tests. The player could fall through the archive floor because the archive was missing collision. The burned hallways fire wall also had no collision so it blocked nothing before the puzzle was solved. I fixed both: I added collision to the archive and replaced the fire wall with a solid version and a burned version that switch when reality changes. Then I added checks for the archive floor and walls and for whether the player can walk through the burned hallway only after the reality change. I also added tests to check that doors, the key, the walls and checkpoints all return to their starting state after restarting the game.

I also evaluated my own tests. My first sprint test passed for the wrong reason: the player ran into the exit door and a loose tolerance hid it. I moved the starting position into open space and tightened the check, so it now confirms the player covers 4.5 m in one second.

These tests helped identify integration problems and gave me a way to check that changes to one system did not break other systems. After each change I re ran every team suite: game 37/37, player 31/31, Collector 28/28, Reality Manager 29/29 and visuals 10/10 all passed.

While playing the game I noticed that if the player quickly looked away from an exhibit and pressed E they could still interact with the previous exhibit. This happened because the interaction system was using the target saved from the previous physics frame. I wrote an automated test that looks at an exhibit, turns away instantly and presses E. I first tried calling _update_target() at the start of _interact() but the test still failed because RayCast3D only updates once per physics frame. I added ray.force_raycast_update() before it and the test passed.

---

### Claim 2

**Competency and level:** System Interrelations at Mastered

**Evidence:**

- [Checkpoint manager: Retry, Restart and the respawn broadcast](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/world/checkpoint_manager.gd#L10-L31)
- [Archive door reading its state from GameState](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/world/archive_door.gd#L4-L24)
- [Player using the shared interaction interface](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/player/player.gd#L66-L88)
- [Safe zones used by the Collector](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/world/trigger_zone.gd)
- [Main game scene connecting every system](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/game.tscn)
- [Collector reset test on the real map](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/test/game_tests.gd#L128-L155)

**Explanation:**

I connected the player, doors, triggers, checkpoints, UI and Collector through shared interfaces and GameState instead of directly connecting every object.

One approach was to let exhibits directly open specific doors. However this would create dependencies between exhibits and doors and make restarting the game more complicated. I used GameState as the shared source of truth so doors and other systems could independently update themselves based on the current puzzle progress. Retry preserves completed objectives while Restart resets the world to its initial state.

This approach also allowed Ehab to integrate the Collector using the `respawn_listener` group and `on_player_respawned` function without requiring changes to the player controller or checkpoint manager. In the same way my safe rooms are `TriggerZone`s in the `safe_zone` group and the Collector checks them to stop chasing without knowing anything about my code. The automated Restart and Retry tests provide evidence that these systems work together correctly.

The trade off I accepted is that every door listens to every GameState change even ones that do not affect it. This costs almost nothing at the size of our game but it would not scale to hundreds of objects.

---

### Claim 3

**Competency and level:** Game Systems at Mastered

**Evidence:**

- [Player movement and sprint](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/player/player.gd#L42-L55)
- [Interaction ray and prompt](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/player/player.gd#L66-L88)
- [Player scene with the 2 m interaction ray](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/player/player.tscn)
- [Movement speed and interaction distance tests](https://github.com/EhabZaidi/ECS-179/blob/66b23b0/prototypes/reality/test/player_tests.gd#L24-L54)
- [Full route through the real museum](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/test/game_tests.gd#L27-L125)

**Explanation:**

I developed the player movement, interaction, door and checkpoint systems to support the exploration, puzzle solving and survival mechanics of our game.

I implemented the speeds from our design document: the player walks at 3 m/s and sprints at 4.5 m/s while the Collector chases at 3.8 m/s. I verified them with automated tests. This creates a balance where walking alone is not enough to escape the enemy but sprinting gives the player a chance to survive. The player also has a limited interaction distance of 2 meters which encourages them to physically explore the environment and approach exhibits. The interaction ray stops at walls so players cannot use objects through them.

I connected movement and interaction with the progression system so that completing puzzles unlocks new areas. Checkpoints let players retry without losing completed objectives which reduces frustration while keeping the tension of the horror experience. Automated tests cover movement speeds, interaction distance, collision and progression through the museum.

I asked two of my friends to play the game without giving them any instructions. I observed that they were comfortable with the walking speed and interaction distance. Initially they had difficulty escaping the Collector because they were unfamiliar with the museum layout. When they played again they used sprinting and corners more effectively to escape. Based on their feedback I decided to keep the existing movement and interaction settings because they provided a good balance between difficulty and gameplay.

---

### Claim 4

**Competency and level:** Design Patterns at Mastered

**Evidence:**

- [Observer: archive door subscribing to GameState.changed](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/world/archive_door.gd#L4-L24)
- [Shared interaction interface used by the player](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/player/player.gd#L66-L88)
- [Template Method: TriggerZone base class](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/world/trigger_zone.gd)
- [Template Method: ExitTrigger extending it](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/world/exit_trigger.gd)
- [Group broadcast on respawn](https://github.com/EhabZaidi/ECS-179/blob/9de0202/prototypes/reality/world/checkpoint_manager.gd#L16-L23)

**Explanation:**

I used several design patterns to make my systems reusable and easier to integrate with other team members' work.

I used the Observer pattern: my doors, key and exit subscribe to the `GameState.changed` signal, so they automatically respond to changes in puzzle progression. This avoided directly connecting each exhibit to individual doors.

I also used a shared interaction interface with `interact()` and `get_prompt()`. This allowed the same player controller to interact with exhibits, description pickups, keys and doors without separate interaction logic for every object. The best evidence that this worked is that Ehab wrote the exhibit and description pickup scripts before my player existed and my player could use them with no changes because they followed the same interface.

I used the Template Method pattern by creating a reusable `TriggerZone` class and extending it with `ExitTrigger`. This prevented duplicating player detection logic while allowing different triggers to perform different actions.

Finally I used group broadcasting for the checkpoint system. This allowed the Collector to respond to player respawning without directly connecting the checkpoint manager to the enemy implementation. These patterns made the game easier to maintain extend and integrate with other gameplay systems.
