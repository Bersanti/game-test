# Godot Scaffold Setup

This repo includes a ready-to-open Godot 4 project scaffold.

## Open in Godot
1. Launch Godot 4.x.
2. Click **Import** and select this folder.
3. Open `res://scenes/main/Main.tscn` and press **Play**.

## Inputs (already wired in project.godot)
- move_up: W
- move_down: S
- move_left: A
- move_right: D
- attack: Mouse Left
- open_skills: Tab
- save_game: F5
- load_game: F9

## Autoloads (already wired in project.godot)
- Game: `res://scripts/core/Game.gd`
- DataRegistry: `res://scripts/core/DataRegistry.gd`
- SaveManager: `res://scripts/core/SaveManager.gd`
- EventBus: `res://scripts/core/EventBus.gd`

## Scene overview
- `Main.tscn`: loads World + UI layers, calls `Game.start_or_load()`.
- `World.tscn`: spawns Player + 3 enemies.
- `Player.tscn`: CharacterBody2D with component nodes.
- `EnemyBasic.tscn`: CharacterBody2D with simple chase AI and health.
- `MeleeHitbox.tscn`: short-lived attack hitbox.

## Save/Load
- Press **F5** to save.
- Press **F9** to load.
- Save file: `user://savegame.json`.
