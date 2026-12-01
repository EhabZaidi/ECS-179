# Narrative puzzle prototype

Standalone Godot 4.5.1 project for Pritul's design handoff. Import this directory's `project.godot` and run with F6/F5, or use:

```sh
godot --path prototypes/narrative --editor
godot --headless --path prototypes/narrative --script tests/test_progression.gd
```

Run commands from the repository root with the Godot 4.5.1 executable named `godot` on PATH. No package installation is required.

The screen shows the current objective, inventory, card text, checkpoint and feedback. Buttons deliberately allow invalid actions so reviewers can verify rejection. Follow: collect fire → place fire → collect curator → place curator → take key → enter archive → collect escape → place escape → exit. Simulate capture after the first rewrite; Retry keeps progression, Restart resets it.

`puzzle_state.gd` is the reusable logic; `content.json` is narrative data; `walkthrough.gd` is a disposable review UI. This is not a 3D scene or Collector implementation. Use the integration guide before adapting it to the team's game.
