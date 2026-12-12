# The Museum of Tomorrow

ECS 179 Gameplay Programming Final Project

## Game Summary

The Museum of Tomorrow is a first-person psychological horror puzzle game. The player is locked inside a museum after closing time. To escape, they collect exhibit descriptions and place them on displays, and each description rewrites reality to match the event it describes. A fire from 1987 burns open a wall, a missing curator's office appears, and a final exhibit about a visitor who left opens the front doors. Placing the first description also wakes the Collector, an entity that patrols the galleries and captures anyone it sees. The player cannot fight it, so they have to break its line of sight and reach a safe room. The game builds tension by making the player decide when it is safe to change reality, not with jump scares.

## Project Resources

- **Web playable version:** [Play on itch.io](https://ehabraza.itch.io/museum-of-tomorrow)
- **Trailer:** [Watch the trailer](docs/media/trailer.mp4)
- **Press kit:** [docs/presskit.md](docs/presskit.md)
- **Design and narrative package:** [docs/README.md](docs/README.md) (plan, museum layout, puzzle specifications, story and team handoffs)
- **Standalone narrative prototype:** [prototypes/narrative/README.md](prototypes/narrative/README.md) (checks puzzle progression without the shared game project)
- **Main Godot project:** [prototypes/reality](prototypes/reality) (open `project.godot` in Godot 4.7; the main scene is `game.tscn`)

## Gameplay Explanation

### Controls

| Key | Action |
| --- | --- |
| W A S D | Move |
| Shift | Sprint |
| Mouse | Look around |
| E | Interact (pick up a description, use an exhibit, take the key, open a door) |
| I | Open the inventory and select a description |
| Esc | Pause menu (resume, restart, quit) |

### How to play

You start in the lobby. The front doors are locked. Look at an object until a prompt appears then press E. To use a description on an exhibit open the inventory with I, select the description, close it and press E at the exhibit.

### Walkthrough

1. **The Forgotten Fire (fire gallery).** Walk north from the lobby into the fire gallery. Pick up *The Great Museum Fire, 1987* from the bench on the left. The way north is blocked by a wall. Select the card and use it on the fire exhibit near that wall. Reality changes: the hallway becomes burned the lighting shifts and the wall collapses opening a passage north. **The Collector wakes up now** and patrols the fire gallery and the service corridor.
2. **The Missing Curator (curator gallery).** Go through the burned gap into the curator gallery. Pick up *The Disappearance of the Curator* from the desk on the left and use it on the curator exhibit. A hidden office appears on the east wall.
3. **The Archive Key (curator's office).** Enter the office and take the key from the desk. The office is a safe room and a checkpoint.
4. **The Visitor Who Left (archive).** Use the key on the archive door at the north end of the curator gallery. Inside pick up *The Visitor Who Left* from the desk and use it on the final exhibit at the far end. This exhibit predicted your disappearance and rewriting it unlocks the front doors.
5. **Escape.** The front doors are open, but the Collector now appears in the archive and **hunts you all the way to the exit**. After a 2 second head start it always knows where you are and ignores safe rooms. Sprint back through the curator gallery, the burned breach and the fire gallery. It runs faster than you walk but slower than you sprint. Watch out: once you pass back through the breach it can cut ahead of you near the lobby. Run through the front doors to reach the ending.

### Tips

- **Safe rooms:** the lobby and the archive. The Collector will not catch you there during the puzzles (but it ignores them during the final hunt).
- **Breaking line of sight:** the Collector sees in a cone in front of it. If it chases you, get around a corner or into a safe room. It follows your trail for a few seconds, searches where it last saw you, then goes back to its patrol.
- **Noise:** it can hear you. Walking is heard from about 3 m and sprinting from about 6 m, even from behind, so walk when it is close and save sprinting for the escape.
- **Getting caught:** choose Retry to go back to your last checkpoint (lobby, office or archive) and keep everything you have collected or Restart to start over.
- Read each description in the inventory. The text tells you what will change in the world when you use it.

## Team Roles and Contributions

Roles and subroles are from our initial plan. The task schedule is in [docs/team-plan.md](docs/team-plan.md). This section lists what each member built, where to find it and how it was tested. Each members competency claims further down give the detailed reasoning and evaluation.

| Member | Main role | Sub-role |
| --- | --- | --- |
| Ehab Zaidi | Game Logic | Gameplay Testing |
| Shloak Gehani | User Interface and Input | Gameplay Testing |
| Mehak Gulati | Player Control and Movement | Door and Trigger System |
| Diego Sanz | Procedural Content Design | Audio |
| Omar Odeh | Technical Artist | Player Onboarding and Tutorial Design |
| Pritul Vachhani | Game Design | Narrative Design and Storytelling |
| Akshitha Rajendran | Animation and Visuals | Environment Design |

### Ehab Zaidi: Game Logic / Gameplay Testing

**Specific work:**
- Set up the shared Godot project (`prototypes/reality`) and turned Pritul's PuzzleState into the `GameState` autoload, the single source of truth for inventory, puzzle flags, key, capture and checkpoint.
- Built the `RealityManager` autoload and the reusable `RealityVariant` component. A variant switches visibility and every collision shape inside it when a puzzle flag changes, which is how all three puzzles change the world.
- Built the `Exhibit` and `DescriptionPickup` interactables that every puzzle object uses.
- Built the Collector enemy: dormant until the first rewrite, then patrol with lookout points, vision cone sight, hearing (walk and sprint distances), chase that follows the player's trail around corners, search, capture, safe zones and checkpoint reset.
- Added the final escape hunt: after the last rewrite the Collector chases the player from the archive to the exit at a speed between walking and sprinting, with an ambush near the lobby.
- Gameplay tweaks from playtesting: faster patrol, the inventory no longer pauses the game, clearer objectives and the controls hint moved to the top right.
- Lighting pass that made the museum readable (ambient light, longer light range).
- Recorded and edited the [game trailer](docs/media/trailer.mp4).

**Source files:** [game_state.gd](prototypes/reality/systems/game_state.gd), [reality_manager.gd](prototypes/reality/systems/reality_manager.gd), [reality_variant.gd](prototypes/reality/systems/reality_variant.gd), [exhibit.gd](prototypes/reality/systems/exhibit.gd), [description_pickup.gd](prototypes/reality/systems/description_pickup.gd), [collector.gd](prototypes/reality/collector/collector.gd), [collector.tscn](prototypes/reality/collector/collector.tscn), [integration README](prototypes/reality/README.md)

**Pull requests:** [#3 Reality Manager](https://github.com/EhabZaidi/ECS-179/pull/3), [#6 Collector AI](https://github.com/EhabZaidi/ECS-179/pull/6), [#13 Lighting](https://github.com/EhabZaidi/ECS-179/pull/13), [#16 Collector final hunt](https://github.com/EhabZaidi/ECS-179/pull/16), [#21 Fire table fix](https://github.com/EhabZaidi/ECS-179/pull/21), [#22 Gameplay tweaks](https://github.com/EhabZaidi/ECS-179/pull/22), [#24 Trailer](https://github.com/EhabZaidi/ECS-179/pull/24)

**Key commits:** [RealityVariant and RealityManager](https://github.com/EhabZaidi/ECS-179/commit/a60fa48), [Exhibit and DescriptionPickup](https://github.com/EhabZaidi/ECS-179/commit/2f70470), [Collector sight, chase and capture](https://github.com/EhabZaidi/ECS-179/commit/b7d7a9a), [search state and safe zones](https://github.com/EhabZaidi/ECS-179/commit/f0f3c43), [trail following and office lookout](https://github.com/EhabZaidi/ECS-179/commit/344fda4), [final escape hunt, ambush and hearing](https://github.com/EhabZaidi/ECS-179/commit/01760ec)

**Testing and iteration:**
- [reality_tests.gd](prototypes/reality/test/reality_tests.gd): 29 automated edge case checks for the Reality Manager and fire puzzle ([commit](https://github.com/EhabZaidi/ECS-179/commit/d60757e)).
- [collector_tests.gd](prototypes/reality/test/collector_tests.gd): 29 automated Collector checks ([first version](https://github.com/EhabZaidi/ECS-179/commit/e72983e), updated for the hunt in [01760ec](https://github.com/EhabZaidi/ECS-179/commit/01760ec)).
- Grey-box [fire_room.tscn](prototypes/reality/test/fire_room.tscn) with a passage probe, used to prove the first puzzle before the real map existed ([commit](https://github.com/EhabZaidi/ECS-179/commit/65e8a9f)).
- Iteration: after testing, the Collector was changed to reset away from the player on respawn with 3 seconds of protection, so a retry could not capture the player again immediately ([commit](https://github.com/EhabZaidi/ECS-179/commit/77a795a)).
- Playtested after each merge and fixed integration bugs, such as a misplaced collision box that blocked the Collector's patrol ([commit](https://github.com/EhabZaidi/ECS-179/commit/807686d)).

### Shloak Gehani: User Interface and Input / Gameplay Testing

**Specific work:**
- HUD with interaction prompts and success or failure feedback.
- Inventory that lists collected descriptions, shows their text, pauses gameplay while open and lets the player select a card to place.
- Pause menu (resume, restart, quit), capture screen with checkpoint retry, and ending screen.
- Connected the UI to the shared `GameState` and gave other systems a small API (`get_selected_card_id`, `show_interaction_prompt`, `show_feedback`, `is_menu_open`, retry and restart signals).

**Source files:** [ui_controller.gd](prototypes/reality/scripts/ui_controller.gd), [hud.gd](prototypes/reality/scripts/hud.gd), [inventory.gd](prototypes/reality/scripts/inventory.gd), [pause_menu.gd](prototypes/reality/scripts/pause_menu.gd), [capture_screen.gd](prototypes/reality/scripts/capture_screen.gd), [ending_screen.gd](prototypes/reality/scripts/ending_screen.gd), [game_ui.tscn](prototypes/reality/scenes/game_ui.tscn), [UI integration guide](prototypes/reality/UI_INTEGRATION.md), [standalone UI prototype](prototypes/ui)

**Pull requests:** [#2 UI and input](https://github.com/EhabZaidi/ECS-179/pull/2), [#4 UI integration](https://github.com/EhabZaidi/ECS-179/pull/4), [#10 Competency claims and testing evidence](https://github.com/EhabZaidi/ECS-179/pull/10), [#14 Design Context claim](https://github.com/EhabZaidi/ECS-179/pull/14)

**Key commits:** [dynamic inventory and description reading](https://github.com/EhabZaidi/ECS-179/commit/9e15dc2), [pause menu](https://github.com/EhabZaidi/ECS-179/commit/92d49a8), [capture, retry and ending screens](https://github.com/EhabZaidi/ECS-179/commit/9b3738f), [integration with GameState](https://github.com/EhabZaidi/ECS-179/commit/d9e1ff6)

**Testing and iteration:**
- [ui_integration_test.tscn](prototypes/reality/test/ui_integration_test.tscn) and the UI prototype's [hud_test.gd](prototypes/ui/scripts/hud_test.gd): test scenes for collecting, placing, restarting and checking the passage.
- [Gameplay testing screenshots](docs/competency-claims/shloak/evidence): interaction prompt, inventory, placing without a selection, correct and incorrect placement, pause, capture, retry and ending.

### Mehak Gulati: Player Control and Movement / Door and Trigger System

**Specific work:**
- **Player control and movement:** first-person `CharacterBody3D` controller with walking (3 m/s), sprinting (4.5 m/s), gravity, mouse look with a pitch limit and WASD, Shift and E input actions. Movement and look stop while a menu is open.
- **Interaction:** a 2 m `RayCast3D` from the camera that stops at walls shows the targets and calls `interact()` with the selected card. It refreshes the ray when E is pressed so the player can never use an object they have already looked away from.
- **Doors and triggers:** archive key, archive door (opens with the key), lobby exit door (opens after the final rewrite), exit trigger that ends the game and a reusable `TriggerZone` used for exits and the Collectors safe rooms.
- **Checkpoints:** lobby, office and archive checkpoint markers and a checkpoint manager that moves the player on Retry and Restart and tells the Collector to reset.
- **Integration:** moved Diego's map into the shared project, fixed its missing archive collision, added the solid and burned fire walls, the sealed office wall and the locked door as reality variants and built the main game scene `game.tscn` that connects the map, player, UI, puzzles, doors, checkpoints, safe zones, Collector and reality visuals.

**Source files:** [player.gd](prototypes/reality/player/player.gd), [player.tscn](prototypes/reality/player/player.tscn), [archive_key.gd](prototypes/reality/world/archive_key.gd), [archive_door.gd](prototypes/reality/world/archive_door.gd), [exit_door.gd](prototypes/reality/world/exit_door.gd), [exit_trigger.gd](prototypes/reality/world/exit_trigger.gd), [trigger_zone.gd](prototypes/reality/world/trigger_zone.gd), [checkpoint.gd](prototypes/reality/world/checkpoint.gd), [checkpoint_manager.gd](prototypes/reality/world/checkpoint_manager.gd), [game.tscn](prototypes/reality/game.tscn), [map/world.tscn](prototypes/reality/map/world.tscn), [PLAYER.md](prototypes/reality/PLAYER.md)

**Pull requests:** [#5 Player, doors, triggers and checkpoints](https://github.com/EhabZaidi/ECS-179/pull/5), [#11 Map integration, reality walls and main game scene](https://github.com/EhabZaidi/ECS-179/pull/11), [#12 Interaction fix and competency claims](https://github.com/EhabZaidi/ECS-179/pull/12)

**Key commits:** [player controller, interaction, doors, triggers and checkpoints](https://github.com/EhabZaidi/ECS-179/commit/66b23b0), [map move, reality walls and game scene](https://github.com/EhabZaidi/ECS-179/commit/9de0202), [interaction refresh fix and regression test](https://github.com/EhabZaidi/ECS-179/commit/3aa5dbc)

**Testing and iteration:**
- [player_tests.gd](prototypes/reality/test/player_tests.gd): Drive the real player with input actions through a grey box museum: walk and sprint speed, walls, reach, all three puzzles, doors, exit, retry and restart.
- [game_tests.gd](prototypes/reality/test/game_tests.gd): On the real map which found the missing archive collision and the fire wall that blocked nothing.
- Playable test level [player_test.tscn](prototypes/reality/test/player_test.tscn) with a fake capture key for checking retry by hand.

### Diego Sanz: Procedural Content Design / Audio

**Specific work:**
- Built the museum map: lobby, fire gallery, curator gallery, curator's office, archive and service corridor, with floors, walls, doorways and room lights.
- Provided the game with realistic sound effects and ambience with the objective of making it a more inmersive experience and enhancing the factor of horror that the game attempts to deliver.

**Source files:** [map/world.tscn](prototypes/reality/map/world.tscn) (current version in the game), [original map project](prototypes/map) [audio files](prototypes/reality/sfx)

**Pull requests:** [#8 Map](https://github.com/EhabZaidi/ECS-179/pull/8) [#26 Game with audio](https://github.com/EhabZaidi/ECS-179/pull/26)

**Key commits:** [basic map added](https://github.com/EhabZaidi/ECS-179/commit/3edadb7), [map project](https://github.com/EhabZaidi/ECS-179/commit/3c2fc84), [small fix](https://github.com/EhabZaidi/ECS-179/commit/ca33cc9) [game with audio](https://github.com/EhabZaidi/ECS-179/commit/190eb1a)

**Testing and iteration:** [map/world.tscn](prototypes/reality/map/world.tscn) is a more advanced version of the initial map, which initially consisted in the layout with light to make visualization easier. The version currently available added sections of the map that would vary according to the actions of the player.

Audio testing was performed implementing it in one of the versions closest to the final one and playing it, since audio is not a part of the design in which any other members of the group relies a lot to do their part.

### Omar Odeh: Technical Artist / Player Onboarding and Tutorial Design

**Specific work:**
- Reality visuals: the gallery light changes color and strength when reality is rewritten with a timed transition so the player can see that the world changed.
- On screen tutorial hints that guide a new player: movement and interaction first then how to open the inventory and use a description hiding after the first rewrite.

**Source files:** [reality_visuals.gd](prototypes/reality/visuals/reality_visuals.gd)

**Pull requests:** [#9 Reality visuals](https://github.com/EhabZaidi/ECS-179/pull/9)

**Key commits:** [reality lighting, transitions and tutorial](https://github.com/EhabZaidi/ECS-179/commit/e0d3baa)

**Testing and iteration:**
- [visuals_tests.gd](prototypes/reality/test/visuals_tests.gd): 10 automated checks for the tutorial hint sequence and the lighting change.
- Added checks for collecting a description without changing the lighting, clearing the transition and restoring the original lighting on restart. I used a short fade instead of a flashing screen since I didn't want the effect to be too distracting. The tutorial is designed to disappear after the first rewrite so the player can explore on their own.

## Pritul Vachhani: Game Design, Narrative Design and Storytelling

**Individual responsibilities:** Game concept, gameplay and puzzle design, museum layout, narrative content, progression prototype, implementation documentation, and playtesting feedback.

### Specific work

- Developed the concept of a museum where changing an exhibit’s description changes reality, connecting the story directly to the player’s actions.
- Produced the game design document defining the exploration loop, interaction rules, inventory behavior, progression gates, Collector behavior, checkpoints, and ending conditions.
- Designed the museum layout, including room connections, player spawn, safe spaces, the fire passage, hidden office, archive, and return route to the exit.
- Specified all three puzzles: **The Forgotten Fire**, **The Missing Curator**, and **The Museum of Tomorrow**. Each specification includes prerequisites, clues, required actions, world changes, recovery behavior, and acceptance criteria.
- Wrote the backstory, opening, ending, exhibit descriptions, environmental notes, and proposed hint text. The three collectible descriptions were incorporated into the shared game’s narrative data.
- Contributed a standalone Godot narrative prototype containing `PuzzleState`, a button-based walkthrough, and automated progression tests. Teammates subsequently adapted the progression logic into the shared `GameState`.
- Provided an integration guide and team schedule identifying responsibilities, dependencies, testing checkpoints, and scope reductions.
- Playtested the assembled prototype and provided feedback on inconsistent versions, wall decoration placement, and the Collector becoming stuck behind glass display cases.

### Source files

- [Design package](docs/README.md)
- [Game design document](docs/game-design.md)
- [Museum layout](docs/museum-layout.md)
- [Puzzle specifications](docs/puzzle-specs.md)
- [Narrative script](docs/narrative.md)
- [Integration guide](docs/integration.md)
- [Team plan](docs/team-plan.md)
- [Narrative prototype](prototypes/narrative)
- [Shared narrative content](prototypes/reality/systems/content.json)

**Pull request:** [#1 — Design, narrative and puzzle prototype](https://github.com/EhabZaidi/ECS-179/pull/1)

**Key commit:** [1db04a2 — Design, narrative and puzzle prototype](https://github.com/EhabZaidi/ECS-179/commit/1db04a2)


### Akshitha Rajendran: Animation and Visuals / Environmental Design

**Specific work:**

- **3D modeling:** Created original museum assets in Blender including regular and broken display cases, columns, broken columns, benches, tables, desks, bookshelves, pedestals, picture frames and exhibit stands. Created both damaged and undamaged props to support the reality rewriting mechanic.
- **Environmental design:** Developed distinct visual identities for each room through wall, floor and ceiling textures, materials and furniture arrangements. Used marble textures and a red carpet for the lobby, burned textures and damaged props for the fire gallery and wooden textures and office furniture for the curator's office.
- **Environmental storytelling:** Selected, scaled and positioned paintings throughout the museum based on the theme of each room. Added picture frames and description plaques to create a more believable museum environment and communicate the narrative through visuals.
- **Spatial design and difficulty:** Carefully positioned and scaled props with the player and Collector's movement in mind. Considered available paths, visibility, hiding opportunities and gradual difficulty progression when arranging furniture and displays.
- **Static and dynamic assets:** Integrated Blender models into Godot and worked on their scene hierarchies, materials, scaling and collisions. Modified existing objects such as the archive key and Collector to accommodate the new models while preserving their gameplay functionality.
- **Collector visuals:** Modeled and integrated the Collector's visual model with Ehab's existing enemy system, accounting for collision geometry, movement and navigation.
- **Integration:** Developed a separate art test scene `museum_art_test.tscn` to experiment with models and textures without altering the main game during development. Integrated the art layer and assets into `game.tscn` while working with the existing map, reality variants, puzzle interactions and enemy systems.

**Source files:** [museum_art.gd](prototypes/reality/art_integration/museum_art.gd), [museum_art_test.tscn](prototypes/reality/art_integration/museum_art_test.tscn), [game.tscn](prototypes/reality/game.tscn), [collector.tscn](prototypes/reality/collector/collector.tscn), [Models](prototypes/reality/art_integration/models), [Textures](prototypes/reality/art_integration/textures), [Original Blender files](assets)

**Pull requests:** [#15 Asset integration](https://github.com/EhabZaidi/ECS-179/pull/15), [#20 Integration fixes](https://github.com/EhabZaidi/ECS-179/pull/20)

**Key commits:** [Model upload](https://github.com/EhabZaidi/ECS-179/commit/676f21b), [Asset integration](https://github.com/EhabZaidi/ECS-179/commit/be1bffe)

**Testing and iteration:**

- [museum_art_test.tscn](prototypes/reality/art_integration/museum_art_test.tscn): Separate test environment for evaluating imported models, textures, materials, scaling and positioning without interfering with the main game or other team members' development.
- Iterated on room textures, painting sizes, furniture arrangements and prop placement based on the player's first-person perspective.
- Repeatedly adjusted the positioning, scaling and collisions of props to accommodate player movement and Collector pathing while providing hiding opportunities and balancing difficulty.
- Addressed display cases obstructing the Collector in the curator gallery and archive, paintings interfering with doorways, overlapping furniture, disappearing textures and incorrect model normals.
- Tested the integrated visuals in `game.tscn` and worked with Ehab to resolve integration issues and merge conflicts while prioritizing gameplay functionality.


### Claim 1: Interaction Design

**Evidence:**

- [Game design document](docs/game-design.md)
- [Puzzle specifications](docs/puzzle-specs.md)
- [Museum layout](docs/museum-layout.md)
- [Narrative script](docs/narrative.md)
- [Narrative walkthrough](prototypes/narrative/walkthrough.gd)

**Explanation:**

My contribution defined how players discover, understand, and interact with the game's puzzles. I designed the sequence of exploring the museum, collecting descriptions, reading their clues, selecting a description, and placing it on the matching exhibit to change reality.

For each puzzle, I specified the initial obstacle, available clues, required interaction, resulting world change, and next objective. In the fire puzzle, for example, the description connects a historical fire to a collapsed wall, helping the player understand why rewriting the exhibit creates a passage.

I also specified feedback and recovery behavior. Incorrect descriptions consume nothing, repeated interactions do not duplicate rewards, and checkpoints preserve completed progress after capture. The design includes proposed hint ladders and consistent names for cards, exhibits, and locations to help players understand their next action.

The standalone walkthrough demonstrates the interaction sequence before its integration into the 3D environment. My teammates implemented the shared UI and first-person interaction systems; my contribution established the intended player experience and the rules those systems support.

This supports Developed because the contribution addresses player actions, understandable feedback, discoverable clues, and recovery from unsuccessful interactions.

### Claim 2: Evaluation and Iteration

**Evidence:**

- [Integration guide and manual acceptance criteria](docs/integration.md)
- [Puzzle acceptance criteria](docs/puzzle-specs.md)
- [Original design and prototype PR](https://github.com/EhabZaidi/ECS-179/pull/1)
- Playtesting observations and feedback documented below

**Explanation:**

I evaluated the assembled prototype by playing it and comparing the experience with the intended design. My feedback addressed whether players were testing the same version, whether the environment displayed correctly, and whether the Collector could move through the playable space.

During playtesting, I identified three specific issues:

- **Prototype version differences:** Some players appeared to be running different versions. I investigated the differences with assistance by comparing repository revisions and launch scenes and trying fresh copies. This led to recommending an exact commit and launch scene for shared playtests.
- **Wall decoration placement:** Some decorations extended outside their intended display areas. I provided feedback that their scale and position needed adjustment to fit the surrounding environment.
- **Collector movement:** The Collector became stuck behind glass display cases. I flagged this because it interrupted pursuit and reduced the intended tension, and recommended reviewing collision boundaries, object clearance, and the pursuit route.

These observations translated playtest experiences into specific improvement requests. They also showed why testing individual systems is insufficient: environment placement and collision can change how the complete game feels and behaves.

My evidence currently demonstrates evaluation and feedback that can guide iteration. Confirming the effectiveness of resulting changes requires repeating the affected situations in an updated build. I do not claim that every reported issue was fixed or that I personally implemented those fixes.

### Claim 3: Versioning and Team Development

**Evidence:**

- [Merged PR #1](https://github.com/EhabZaidi/ECS-179/pull/1)
- [Contribution commit](https://github.com/EhabZaidi/ECS-179/commit/1db04a2)
- [Team plan](docs/team-plan.md)
- [Integration guide](docs/integration.md)

**Explanation:**

My contribution was submitted through the separate `pritul/museum-design-narrative` branch and merged through PR #1. The standalone prototype allowed teammates to develop the shared game independently.

The documentation established consistent card and exhibit IDs, room names, progression flags, implementation boundaries, and acceptance criteria. The team plan identified dependencies between design, programming, environment assembly, visuals, and UI.

During playtesting, some players appeared to be using different prototype versions. I investigated the differences with assistance by comparing repository revisions and launch scenes and trying fresh copies. This highlighted the importance of identifying the exact commit and scene used for a playtest.

My contribution supported collaboration through a traceable PR, implementation documentation, and feedback about version consistency.

### Claim 4: Debugging and Testing

**Evidence:**

- [Automated progression tests](prototypes/narrative/tests/test_progression.gd)
- [Validation record and acceptance matrix](docs/integration.md)
- [Prototype run instructions](prototypes/narrative/README.md)
- Playtesting observations documented below

**Explanation:**

The contribution includes 44 automated checks covering progression and invalid interactions. These check missing prerequisites, incorrect descriptions, duplicate collection, repeated rewrites, capture, retained checkpoint progress, ending conditions, and restart.

The recorded prototype validation passed all 44 checks. The suite also checks narrative data for valid mappings, nonempty descriptions, and unique IDs.

I also playtested the assembled prototype and provided feedback on problems that progression tests alone would not reveal:

- **Version consistency:** Some players appeared to be running different versions of the prototype. I investigated repository and launch-scene differences with assistance.
- **Decoration placement:** Some wall decorations extended outside their intended display areas. I recommended reviewing their placement and scale.
- **Collector movement:** The Collector became stuck behind glass display cases. I flagged the issue and recommended checking collision boundaries, object clearance, and the pursuit route.

These observations demonstrate testing and diagnosis of the assembled experience. They do not establish that I personally implemented or verified every resulting fix.

### Testing and iteration

**Recorded prototype validation:**

- 44 automated progression and content checks passed.
- The standalone walkthrough started without script or resource errors.
- Narrative data and documentation links were checked for consistency.

**Personal playtesting and feedback:**

- Investigated inconsistent prototype versions and differences between launch scenes.
- Identified wall decorations extending outside their intended placement areas.
- Observed the Collector getting stuck behind glass display cases.
- Provided feedback on environment placement and enemy movement.
- Recommended sharing an exact commit and launch scene so testers could reproduce problems consistently.

**Follow-up verification:**

- Confirm testers are using the same repository version and launch scene.
- Inspect wall decorations after placement and scale adjustments.
- Repeat Collector encounters around the glass display cases to check whether pursuit remains blocked.
- Complete a full run covering all three puzzles, capture and retry, escape, and restart.

### Akshitha Rajendran: Animation and Visuals

**Specific work:**
- Modeled museum props in Blender (broken columns, broken display case, broken wall, exhibit description stand, museum bench, pedestal, picture frame) and added a bookshelf, chairs, display case, description plaque and a suit model for the Collector.
- Exported the models to `.glb` and built an art layer (`museum_art.gd`) that adds textured walls and floors, gallery paintings, exhibit plaques and card textures, replaces placeholder furniture, and puts the suit model on the Collector without changing any collision or puzzle scripts.

**Source files:** [art_integration/museum_art.gd](prototypes/reality/art_integration/museum_art.gd), [art_integration/models](prototypes/reality/art_integration/models), [art_integration/textures](prototypes/reality/art_integration/textures), [art test scene](prototypes/reality/art_integration/museum_art_test.tscn), [original .blend files](assets)

**Pull requests:** [#15 Asset integration](https://github.com/EhabZaidi/ECS-179/pull/15)

**Key commits:** [model upload](https://github.com/EhabZaidi/ECS-179/commit/676f21b), [asset integration](https://github.com/EhabZaidi/ECS-179/commit/be1bffe)

**Testing and iteration:** *(Akshitha: add your sub role, how the models were brought into Godot and any iteration here.)*

## Competency Claims

## Omar Odeh

**Main role:** Technical Artist · **Sub-role:** Player Onboarding and Tutorial Design

**Individual responsibilities:** Reality visuals, lighting, tutorial design and testing.

### Claim 1

**Competency and level:** UI/UX at Developed

**Evidence:**

- [Reality visuals and tutorial](prototypes/reality/visuals/reality_visuals.gd)
- [Visual tests](prototypes/reality/test/visuals_tests.gd)
- [Pull Request #9](https://github.com/EhabZaidi/ECS-179/pull/9)

**Explanation:**

My main goal with the tutorial was to help the player understand the mechanics without giving away too much information. Since our game is a horror game I didn't want there to be instructions constantly on the screen.

I made the tutorial depend on the player's progression and had it disappear after the first reality rewrite. I also added visual feedback through lighting changes and a short fade so the player can tell when they changed reality without having to rely entirely on text.

---

### Claim 2

**Competency and level:** System Interrelations at Developed

**Evidence:**

- [Reality visuals](prototypes/reality/visuals/reality_visuals.gd)
- [Main game scene](prototypes/reality/game.tscn)
- [Implementation commit](https://github.com/EhabZaidi/ECS-179/commit/e0d3baa)

**Explanation:**

I connected my visual system to Ehab's GameState and RealityManager using Godot's signals. This allowed my system to respond to changes in the game without having to create another system that keeps track of player progression.

For example when the fire exhibit is rewritten the lighting changes and the tutorial disappears. My system is responsible for the visual feedback while the actual puzzle logic is handled separately.

---

### Claim 3

**Competency and level:** Evaluation and Iteration at Developed

**Evidence:**

- [Automated visual tests](prototypes/reality/test/visuals_tests.gd)

**Explanation:**

I created 10 automated checks for my implementation. Some of these include checking the normal and altered lighting, making sure the transition clears and checking that restarting the game restores the original lighting.

I also included checks for the tutorial. I wanted to make sure the visual changes were happening at the right points in the game and not just whenever the player picked up an object. Having these tests gives us a way to check for issues when other changes are made to the game.

---

### Claim 4

**Competency and level:** Design Context at Developed

**Evidence:**

- [Game design document](docs/game-design.md)
- [Reality visuals](prototypes/reality/visuals/reality_visuals.gd)

**Explanation:**

Since our game is based around psychological horror I wanted the lighting to contribute to the atmosphere while also having an actual purpose.

I used warmer lighting for the normal museum and cooler and dimmer lighting for the altered state. This helps the player distinguish between the two. I also went with a short fade rather than a flashing screen because I wanted the player to notice the change but still be able to focus on the game itself.

---

### Claim 5

**Competency and level:** Versioning and Team Development at Developed

**Evidence:**

- [Pull Request #9](https://github.com/EhabZaidi/ECS-179/pull/9)
- [Reality visuals and tutorial commit](https://github.com/EhabZaidi/ECS-179/commit/e0d3baa)

**Explanation:**

I used GitHub to contribute my part of the game while my teammates were working on their own systems. I had to make sure my visuals and tutorial worked with the existing game logic rather than making unnecessary changes to other people's work.

My implementation and tests were submitted through a pull request so they could be integrated into the shared project.

---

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

**Main role:** Player Control and Movement · **Sub-role:** Door and Trigger System

**Individual responsibilities:** Player control and movement, interaction system, doors, triggers, checkpoints and integrating the main game scene.

**Collaboration:** Diego built the original museum map, Ehab built GameState, the Reality Manager and the Collector, Shloak built the UI, Omar built the reality visuals and Pritul wrote the design documents. My parts are the files listed under each claim, plus moving Diego's map into the shared project and adding its collision fix and reality walls in [Pull Request #11](https://github.com/EhabZaidi/ECS-179/pull/11).


### Claim 1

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

### Claim 2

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

### Claim 3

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

## Ehab Zaidi

**Individual responsibilities:** game logic (GameState, Reality Manager, puzzle interactables, Collector AI), gameplay testing and merging the team's pull requests.

### Claim 1

**Competency and level:** System Interrelations at Mastery

**Evidence:**
- Collector activation from game state: [`_sync_with_game_state()`](https://github.com/EhabZaidi/ECS-179/blob/01760ec/prototypes/reality/collector/collector.gd#L117-L126) and [`collector_active()`](https://github.com/EhabZaidi/ECS-179/blob/main/prototypes/reality/systems/game_state.gd#L98)
- Checkpoint contract: [`on_player_respawned()`](https://github.com/EhabZaidi/ECS-179/blob/01760ec/prototypes/reality/collector/collector.gd#L145-L166) through the `respawn_listener` group
- Final hunt and ambush: [`_start_hunt()` / `_hunt()` / `_on_ambush_trigger()`](https://github.com/EhabZaidi/ECS-179/blob/01760ec/prototypes/reality/collector/collector.gd#L284-L315)
- Hearing tied to player movement: [`_can_hear_player()`](https://github.com/EhabZaidi/ECS-179/blob/01760ec/prototypes/reality/collector/collector.gd#L340-L346)
- Inventory no longer pauses the game: [commit dd5ac9f](https://github.com/EhabZaidi/ECS-179/commit/dd5ac9f)
- [collector_tests.gd](prototypes/reality/test/collector_tests.gd) (29 checks), [PR #16](https://github.com/EhabZaidi/ECS-179/pull/16)

**Explanation:**

The Collector is the system that connects the most other systems in the game, so I designed it to react to them instead of controlling them. It never checks puzzle objects directly. It listens to `GameState.changed`, so the fire rewrite wakes it up, the curator rewrite turns on the office lookout (a waypoint with an `only_if` flag) and the final rewrite switches it into the hunt. It works with Mehak's checkpoints through the `respawn_listener` group, so neither system needs a reference to the other. Capture goes through `GameState.capture()`, which Shloak's UI already listened to.

These connections create gameplay that no single system has alone. Hearing uses the player's speed, so walking (2 m) and sprinting (6 m) become a stealth decision. Safe zones protect the player during the puzzles but are ignored during the hunt. The office checkpoint respawns the Collector at the fire breach. I also removed the pause from the inventory so that choosing the right description while the Collector is nearby becomes part of the threat. That change connects the puzzle system and the enemy system in a way the original design did not.

I evaluated the result through 29 automated checks covering each state change and playtests after every merge. Playtesting found problems that only appeared when systems interacted. The art layer's furniture collision blocked the patrol, and the hunt retry was too easy because respawn protection from the checkpoint system was also applied during the hunt. I fixed both, which shows the connections were tested in the integrated game, not just separately.

---

### Claim 2

**Competency and level:** Evaluation and Iteration at Developed

**Evidence:**
- Trail following after the Collector got stuck in doorways: [commit 344fda4](https://github.com/EhabZaidi/ECS-179/commit/344fda4)
- Hunt, capture distance and retry tuning: [commit 01760ec](https://github.com/EhabZaidi/ECS-179/commit/01760ec)
- Respawn protection after retries were unfair: [commit 77a795a](https://github.com/EhabZaidi/ECS-179/commit/77a795a)
- Faster patrol, objective and inventory changes: [commit dd5ac9f](https://github.com/EhabZaidi/ECS-179/commit/dd5ac9f)
- Patrol blocked by misplaced collision: [commit 807686d](https://github.com/EhabZaidi/ECS-179/commit/807686d)

**Explanation:**

I playtested the Collector repeatedly and changed it based on what I observed. It got stuck on door frames when chasing in a straight line, so I made it follow the player's recorded trail when the direct path is blocked. It could follow right behind a walking player without catching them, because its capture distance (0.8 m) was shorter than the distance at which the two bodies touch (0.75 m plus movement in that frame), so I raised it to 1.0 m. Retrying the hunt was too easy, so it now restarts 3.5 m behind the player. The patrol felt slow, so I raised its speed while keeping it below walking speed so sneaking still works. Each change was tested again in the game and against the automated tests.

---

### Claim 3

**Competency and level:** Game Design Reasoning at Developed

**Evidence:**
- Office lookout with an `only_if` flag and the office no longer a safe room: [commit 344fda4](https://github.com/EhabZaidi/ECS-179/commit/344fda4)
- Hunt speed, ambush and hearing exports: [collector.gd](https://github.com/EhabZaidi/ECS-179/blob/01760ec/prototypes/reality/collector/collector.gd)
- Inventory without pause: [commit dd5ac9f](https://github.com/EhabZaidi/ECS-179/commit/dd5ac9f)

**Explanation:**

I made the Collector's rules support the game's goal of tense, careful exploration. The hunt speed (4.3) is between walking (3.0) and sprinting (4.5), so the player can only escape by sprinting. Hearing is 2 m when walking and 6 m when sprinting, which rewards walking quietly behind it but makes sprinting risky. The office lookout only happens after the curator rewrite, when the player has a reason to be in the office. I removed the office from the safe rooms, because a lookout into a room where you can't be caught has no meaning. The ambush at the fire breach moves the Collector in front of the lobby during the hunt, which forces the player to go around it instead of running in a straight line.

---

### Claim 4

**Competency and level:** Versioning and Team Development at Developed

**Evidence:**
- Feature branches and pull requests: [#3](https://github.com/EhabZaidi/ECS-179/pull/3), [#6](https://github.com/EhabZaidi/ECS-179/pull/6), [#13](https://github.com/EhabZaidi/ECS-179/pull/13), [#16](https://github.com/EhabZaidi/ECS-179/pull/16), [#21](https://github.com/EhabZaidi/ECS-179/pull/21), [#22](https://github.com/EhabZaidi/ECS-179/pull/22), [#24](https://github.com/EhabZaidi/ECS-179/pull/24)
- Teammates' PRs I merged: [#1](https://github.com/EhabZaidi/ECS-179/pull/1), [#2](https://github.com/EhabZaidi/ECS-179/pull/2), [#4](https://github.com/EhabZaidi/ECS-179/pull/4), [#5](https://github.com/EhabZaidi/ECS-179/pull/5), [#9](https://github.com/EhabZaidi/ECS-179/pull/9), [#11](https://github.com/EhabZaidi/ECS-179/pull/11), [#12](https://github.com/EhabZaidi/ECS-179/pull/12), [#17](https://github.com/EhabZaidi/ECS-179/pull/17)
- [.gitignore](.gitignore) and the [integration README](prototypes/reality/README.md)

**Explanation:**

I set up the shared repository and Godot project, and kept the generated `.godot` folder out of version control so teammates on different machines did not get conflicts. Each change I made went on its own branch (`ehab/reality-manager`, `ehab/collector-ai`, `ehab/fire-table-collision` and so on) and was merged through a pull request. As the owner of the repository I checked and merged most of the team's pull requests, pulling each one locally and running the game and the tests before merging. I also wrote the integration README so teammates knew the shared contracts, such as the `GameState` signals and the `respawn_listener` group, before connecting their systems.

---

### Claim 5

**Competency and level:** Code Standards and Review at Developed

**Evidence:**
- [collector.gd](https://github.com/EhabZaidi/ECS-179/blob/01760ec/prototypes/reality/collector/collector.gd): typed GDScript, exported tuning values and `##` doc comments
- [reality_variant.gd](prototypes/reality/systems/reality_variant.gd) and [game_state.gd](prototypes/reality/systems/game_state.gd)
- Fixes after reviewing the art merge: [commit 3c3b5ed](https://github.com/EhabZaidi/ECS-179/commit/3c3b5ed), [commit 807686d](https://github.com/EhabZaidi/ECS-179/commit/807686d)

**Explanation:**

My scripts use static typing, clear section headers and doc comments on public functions. Every tuning value (speeds, sight range, hearing distances, hunt timing) is an `@export`, so designers can change them in the Inspector without editing code, which is how the patrol speed was tuned in `game.tscn`. When reviewing teammates' work before merging, I checked the scene files as well as the scripts. After the art merge, this review found the player start saved inside the sealed office and several collision shapes dragged away from their objects. One of them blocked the Collector's patrol, and I fixed it and reported the issue to the artist.


## Akshitha Rajendran

**Main role:** Animation and Visuals

**Sub-role:** Environmental Design

**Individual responsibilities:** Original 3D modeling, visual direction, environmental storytelling, static and dynamic asset integration, materials, textures, spatial design and testing.

**Collaboration:** Worked with Diego's museum layout, Ehab's reality and Collector systems and Mehak's integrated game scene to develop the museum's visual environment without compromising the existing gameplay mechanics.

### Claim 1

**Competency and level:** Design Context at Mastered

**Evidence:**

- [Original Blender models](assets)
- [Museum models](prototypes/reality/art_integration/models)
- [Textures](prototypes/reality/art_integration/textures)
- [Museum art integration](prototypes/reality/art_integration/museum_art.gd)
- [Main game scene](prototypes/reality/game.tscn)
- [Game design document](docs/game-design.md)
- [Asset integration PR](https://github.com/EhabZaidi/ECS-179/pull/15)

**Explanation:**

My responsibility was to develop the visual identity of the museum and make the environment support the narrative and gameplay of our psychological horror game. I wanted the museum to feel like an actual place with a history behind it rather than just a series of rooms the player has to walk through.

I designed and modeled a large variety of museum assets in Blender including display cases, columns, benches, tables, desks, bookshelves, pedestals, picture frames, description plaques and exhibit stands. I made decisions about where each asset would be used based on the context of the room. I also created damaged versions of display cases and columns since the game revolves around rewriting reality and changing the environment.

A large part of my environmental design was working on the wall and floor textures. I used marble textures, columns, traditional furniture and a red carpet in the lobby to establish what the museum normally looks like. I contrasted this with burned textures and damaged display cases in the fire gallery to communicate the destruction that took place. For the curator's office I used wooden textures, bookshelves and office furniture to make it feel more personal and different from the public exhibition areas. I also selected and positioned paintings throughout the museum based on the visual theme of each room.

Rather than reusing the same textures and props throughout the museum, I created distinct environments to give each room its own visual identity while maintaining a consistent overall aesthetic.

The props were also carefully positioned with both the player and the Collector's movement in mind. I considered the spacing between objects, available paths, visibility and opportunities for the player to hide. I wanted the placement of each asset to serve a visual purpose while also contributing to the gameplay and difficulty of each room.

I believe this demonstrates Mastery because my design decisions were based on the genre, narrative, spatial layout and player experience rather than purely aesthetics. I used the environment as another way of telling the story while also supporting the core gameplay mechanics.

---

### Claim 2

**Competency and level:** Evaluation and Iteration at Mastered

**Evidence:**

- [Museum art test scene](prototypes/reality/art_integration/museum_art_test.tscn)
- [Museum art integration](prototypes/reality/art_integration/museum_art.gd)
- [Main game scene](prototypes/reality/game.tscn)
- [Asset integration PR](https://github.com/EhabZaidi/ECS-179/pull/15)
- [Integration fixes PR](https://github.com/EhabZaidi/ECS-179/pull/20)

**Explanation:**

Throughout development I went through several iterations of my models, textures and environmental design. I created a separate test scene (`museum_art_test.tscn`) to evaluate the appearance, scale and positioning of my assets without directly altering the main game. This allowed me to experiment with my models and textures without interfering with the systems my teammates were still developing.

One of the bigger challenges was adapting my prop placement to work with the Collector's pathing. I had to repeatedly adjust the positioning, scaling and collision of display cases, columns, benches and tables to allow both the player and the Collector to move freely while still giving the player opportunities to hide behind larger objects and break the Collector's line of sight.

I also considered how the arrangement and spacing of props could affect the difficulty of each room. I iterated on these arrangements with the goal of creating a gradual increase in difficulty as the player progressed through the museum. I wanted escaping the Collector to feel challenging but not unfair due to poorly positioned objects or restricted movement.

Some specific issues I worked on were display cases obstructing the Collector in the curator gallery and archive, paintings interfering with doorways and overlapping furniture. I also made several revisions to wall textures, painting sizes and furniture arrangements based on how they looked from the player's perspective.

Aside from the design decisions I also had to work through technical issues such as disappearing textures, incorrect model normals and missing collisions. Integrating everything into the main game brought up additional issues that I worked with Ehab to resolve.

I believe this demonstrates Mastery because my iterations went beyond improving the appearance of the game. I evaluated how my environmental design affected difficulty, enemy navigation, player movement and the overall gameplay experience and made changes accordingly.

---

### Claim 3

**Competency and level:** System Interrelations at Developed

**Evidence:**

- [Museum art integration](prototypes/reality/art_integration/museum_art.gd)
- [Main game scene](prototypes/reality/game.tscn)
- [Models](prototypes/reality/art_integration/models)
- [Collector scene](prototypes/reality/collector/collector.tscn)
- [Pull Request #15](https://github.com/EhabZaidi/ECS-179/pull/15)
- [Pull Request #20](https://github.com/EhabZaidi/ECS-179/pull/20)

**Explanation:**

One of the bigger challenges with my role was integrating the visual environment with systems that were being developed independently by my teammates. This required more than just importing my Blender models into Godot.

For existing objects such as the archive key and the Collector I had to modify node types and scene hierarchies to accommodate the new models while maintaining their original functionality. I also had to rework collision shapes and adjust them according to the dimensions and positioning of the imported models so that interactions and movement would still work as intended.

I worked with static and dynamic assets and had to consider how they would behave alongside the reality rewriting mechanic. The visuals needed to support the changes happening in the game without interfering with the existing puzzle logic.

I also modeled and integrated the Collector's visual model with Ehab's existing enemy system. I had to account for the relationship between the model, its collision geometry and the existing movement and navigation behavior rather than treating the model as a separate visual object.

This also applied to environmental props. For example a display case could look fine visually but still prevent the Collector from reaching the player or interfere with an exhibit interaction. I had to account for how the visual geometry, physics and interaction systems worked together.

This project helped me understand how closely the visual, physics and gameplay systems are connected and how integrating new assets can require changes to several existing systems.

---

### Claim 4

**Competency and level:** Versioning and Team Development at Developed

**Evidence:**

- [Model upload commit](https://github.com/EhabZaidi/ECS-179/commit/676f21b)
- [Asset integration commit](https://github.com/EhabZaidi/ECS-179/commit/be1bffe)
- [Museum art test scene](prototypes/reality/art_integration/museum_art_test.tscn)
- [Pull Request #15](https://github.com/EhabZaidi/ECS-179/pull/15)
- [Pull Request #20](https://github.com/EhabZaidi/ECS-179/pull/20)

**Explanation:**

I used GitHub throughout development to manage my original Blender models, exported assets, textures and Godot integration. Since the museum's environment was connected to almost every other part of the game I had to be careful about how I introduced my changes into the shared project.

I intentionally developed and tested my visuals in a separate scene so my teammates could continue working on their systems without being affected by my changes. Once I was ready to integrate the visuals into the main game I had to account for changes my teammates had made to the map, puzzle systems and Collector.

I ran into merge conflicts involving the main game scene and had to make decisions about which changes to preserve. My priority was maintaining a functional game even if that meant losing or reworking some of my own visual additions.

I communicated with my teammates throughout the integration process and worked with Ehab to test and resolve issues with the final version of the game.

This gave me experience managing a large number of visual assets within a collaborative programming project and understanding how to safely integrate my work with systems developed by other people.


## Diego Sanz

**Main role:** Procedural content design

**Sub-role:** Audio

**Individual responsibilities:** Map layout, design and transformations; audio implementation.

**Collaboration:** The first phase of my work involved me having to design a baseline for other group members to work, but the more advanced the creation of the map became, the more I benefitted from collaboration with my peers. When that part was done and all I had left was sound implementation, I completely relied on the structures that the rest of the group had created to be able to do my job correctly and test it easily.

### Claim 1

**Competency and level:** Debugging and Testing at Developed

**Evidence:**

- [Capture screen audio moved to `open_capture_screen()` to fix respawn-trigger bug](prototypes/reality/scripts/capture_screen.gd)
- [Pickup audio reference fix on `DescriptionPickup` and `ArchiveKey`](prototypes/reality/systems/description_pickup.gd)
- [Inventory state separation fixing "Back to Inventory" double-trigger](prototypes/reality/scripts/inventory.gd)
- [Commit history showing audio integration and bug fixes](https://github.com/EhabZaidi/ECS-179/pull/26)

**Explanation:**

I systematically investigated and resolved several runtime failures while integrating audio across the player, NPC, pickups, and UI systems.

When implementing the capture/lose sound effect, testing showed that the sound only played when the player respawned rather than when they were caught. By tracing the capture and respawn lifecycle across `Collector`, `Player`, and the capture screen, I determined that tying the sound to the player/NPC flow conflicted with reset behavior and moved the trigger to `open_capture_screen()` on the capture screen `CanvasLayer` instead.

When adding pickup sounds to `DescriptionPickup` and `ArchiveKey`, both failed silently. Rather than guessing, I added targeted runtime logging inside `interact()` to inspect both the `AudioStreamPlayer` reference and its `stream` property. The log output showed that both were `null` at runtime even though the node and audio file existed in the scene, which isolated the failure to `@onready` scene-tree path resolution rather than audio bus or import settings. I then resolved the reference issue and verified playback in-game.

I also diagnosed a UI state bug where clicking "Back to Inventory" from a description view re-triggered the inventory-open sound. By tracing how visibility and open state were handled, I separated the overall inventory open state from the description-view state so returning to the inventory no longer replays the open cue.

---

### Claim 2

**Competency and level:** Interaction Design at Developed

**Evidence:**

- [Player footstep cadence tied to walk/sprint speed and grounded state](prototypes/reality/player/player.gd)
- [Collector audio feedback distinguishing active threat states from patrol/dormant](prototypes/reality/collector/collector.gd)
- [Inventory audio distinguishing open, description reading, and general button presses](prototypes/reality/scripts/inventory.gd)
- [Capture screen audio cue on player loss](prototypes/reality/scripts/capture_screen.gd)

**Explanation:**

I designed and implemented audio feedback across gameplay and UI interactions so players receive clear, responsive cues about movement, enemy threat level, and menu actions without relying solely on visuals.

For player movement, I tied randomized footstep sounds to a step interval that only fires while the player is grounded, moving, and not in a menu, with a faster cadence when sprinting than when walking. This gives immediate tactile feedback for movement speed and aligns with the Collector's hearing mechanics. For enemy encounters, I attached 3D positional noise to the Collector only during `CHASE`, `SEARCH`, and `HUNT` states (silencing it in `PATROL` and `DORMANT`), so players can read when they have been detected and gauge the enemy's proximity in 3D space.

In the UI, I iterated on the inventory audio after testing revealed two interaction issues: returning from a description view via "Back to Inventory" was re-triggering the inventory-open sound, and description reads needed to feel distinct from standard button clicks. I separated inventory open state from description-view state so "Back to Inventory" no longer replays the open cue, and routed the description action to its own `AudioStreamPlayer` while keeping other inventory buttons on a shared click sound.

---

### Claim 3

**Competency and level:** Game Design Reasoning at Developed

**Evidence:**

- [Museum level scene and spatial layout (`game.tscn` / `museum.tscn`)](prototypes/map/world.tscn)
- [Initial museum layout sketch / design document](docs/museum-layout.md)
- [Dynamic world structures responding to player actions](prototypes/reality/game.tscn)

**Explanation:**

I translated our initial concept of a museum setting into a playable 3D level with dimensions, sightlines, and dynamic structures designed to support exploration, puzzle solving, and stealth/chase encounters, while also being mindful of keeping the layout realistic at the same time as comfortable.

To turn the concept into a functional space, I calibrated room sizes, hallway widths, and object placement to the game's movement and interaction metrics, ensuring doors were wide enough to navigate smoothly while sprinting or evading the Collector, yet within the realm of realistic proportions, which would also give corners and sightlines tactical value. Rather than building a linear set of rooms, I organized the layout to encourage spatial orientation and backtracking between exhibits, safe areas, and key objectives.

I also integrated structures within the museum that change in response to player actions (such as doors unlocking or environmental elements shifting as puzzles are solved and items are collected). Tying physical changes in the map to player progression makes the environment feel reactive and communicates progress spatially—opening new routes and altering how the player navigates the museum without relying solely on text prompts.
