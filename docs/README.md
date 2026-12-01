# The Museum of Tomorrow design package

Design owner: Pritul. Submission deadline: December 6, 2026. Feature freeze: December 3.

This package turns the Development Roadmap into an implementation baseline for a short first-person horror puzzle game. The three-puzzle route is the target; the one-gallery route is the contingency. New tuning values and exact narrative text below are proposed design decisions for team review.

## Read in this order

1. [Game design](game-design.md): player rules, scope and Collector behavior.
2. [Museum layout](museum-layout.md): room plan, dimensions and progression.
3. [Puzzle specifications](puzzle-specs.md): prerequisites, solutions, recovery and acceptance criteria.
4. [Narrative script](narrative.md): introduction, descriptions, clues and ending.
5. [Team assignments](team-plan.md): individual deliverables and dated handoffs.
6. [Integration and testing](integration.md): starter status, interfaces and release checks.

The standalone [Godot prototype](../prototypes/narrative/README.md) exercises collection, placement, irreversible progression, checkpoint recovery and the ending. It is a text interface for validating puzzle logic, not a finished 3D game.

## Source and repository baseline

The source is the supplied Development Roadmap conversation, including the revised December 6, 2026 schedule and seven-person role table. The Forgotten Fire originated in the concept; the Missing Curator and final escape rewrite were suggested scope choices in that roadmap and are adopted here as the implementation baseline.

Repository inspected: EhabZaidi/ECS-179, main commit `97aaa0ff3dade9b335e26e33bb755f9f834feaaa`. It contains only README.md. No existing Godot version, scenes, team implementation or repository-specific instructions were present. The prototype therefore lives in its own directory and does not establish a root game project or replace anyone's systems. Check main and open branches again before integration.
