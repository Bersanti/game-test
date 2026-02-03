# Godot Blueprint (variable timestep, component-based, data-driven, local save)

This blueprint is the implementation source of truth for the initial scaffold.

## A) Locked decisions
- **Engine**: Godot 4.x (GDScript)
- **Timestep**: variable timestep for gameplay logic via `_process(delta)`; movement/physics via `_physics_process(delta)` and `CharacterBody2D`
- **Architecture**: component-based via child nodes (Movement/Aim/Combat/Health/Stats/Skills/etc.)
- **Data-driven**: JSON definitions loaded by a DataRegistry
- **Save**: local, versioned JSON at `user://savegame.json`

## B) Folder structure
```
res://
  data/
    db/
      game_data.json
  scenes/
    main/
      Main.tscn
    world/
      World.tscn
    entities/
      player/
        Player.tscn
      enemy/
        EnemyBasic.tscn
      hitboxes/
        MeleeHitbox.tscn
    ui/
      HUD.tscn
      SkillMenu.tscn
      OptimizerPicker.tscn
  scripts/
    core/
      Constants.gd
      Game.gd
      DataRegistry.gd
      SaveManager.gd
      EventBus.gd
    gameplay/
      Modifier.gd
      StatBlock.gd
      SkillProgress.gd
      TotalLevel.gd
      Targeting.gd
    components/
      MovementComponent.gd
      AimComponent.gd
      AggroSensorComponent.gd
      CombatComponent.gd
      HealthComponent.gd
      StatsComponent.gd
      SkillsComponent.gd
    ui/
      HUD.gd
      SkillMenu.gd
      OptimizerPicker.gd
  README_SETUP.md
```

## C) Input actions (InputMap)
- `move_up` (W)
- `move_down` (S)
- `move_left` (A)
- `move_right` (D)
- `attack` (Mouse Left)
- `open_skills` (Tab)
- `save_game` (F5)
- `load_game` (F9)

## D) Scene composition
### 1) `Main.tscn`
- Instantiates `World.tscn` and `HUD.tscn`
- On ready: `Game.start_or_load()`

### 2) `World.tscn`
- Basic container with a TileMap (optional), Entities node, Player, and 3 Enemies

### 3) `Player.tscn` (root `CharacterBody2D`)
- `Sprite2D`, `CollisionShape2D`
- `Components` (Node) with:
  - `MovementComponent`
  - `AimComponent`
  - `StatsComponent`
  - `HealthComponent`
  - `SkillsComponent`
  - `AggroSensorComponent` (Area2D)
  - `CombatComponent`
- `HitboxSpawn` (Marker2D)

### 4) `EnemyBasic.tscn` (root `CharacterBody2D`)
- `Sprite2D`, `CollisionShape2D`, `HealthComponent`
- Simple AI: idle or move toward player if within ~200px

### 5) `MeleeHitbox.tscn` (root `Area2D`)
- `CollisionShape2D`
- Lives for `active_time` (~0.12s)
- Damages enemies once per spawn and reports hits for XP

## E) Component responsibilities
- **MovementComponent**: reads WASD, sets velocity, calls `move_and_slide()`, emits distance moved
- **AimComponent**: aims to mouse; exposes direction/angle
- **AggroSensorComponent**: tracks nearby enemies
- **CombatComponent**: cooldowns, spawns hitbox, selects target
- **HealthComponent**: hp, damage/heal, death signal
- **StatsComponent**: base stats + modifiers, provides final stat values
- **SkillsComponent**:
  - skill XP/levels (0–60)
  - optimizer points every 3 levels (20 at 60)
  - max 10 unique optimizers, rank 1–2
  - applies optimizer effects to stats
  - computes Total Level

## F) Data-driven JSON schema (game_data.json)
- **stats**: base player stats
- **skills**: list of skill defs with `xp_curve` and `optimizers`
- **total_optimizers**: total-level optimizer definitions

Each **optimizer** contains `effects` with:
- `type`: `STAT_MOD`
- `stat_id`
- `op`: `flat` | `add_pct` | `mul_pct`
- `rank_values`: `[rank1, rank2]`

## G) Optimizer rules
- Skill cap: 60
- Optimizer points: `floor(level/3)` (20 at level 60)
- Max 10 unique optimizers per skill
- Each optimizer rank 1–2

## H) Total Level formula
For each skill `i`:
- `L_i = level (0–60)`
- `P_i = points spent (0–20)`
- `C_i = 0.75*(L_i/60) + 0.25*(P_i/20)`

Total:
- `C_total = average(C_i)`
- `TotalLevel = floor(100 * C_total)`

## I) Save schema (JSON)
Saved at `user://savegame.json`:
```json
{
  "version": 1,
  "player": {
    "pos": [0, 0],
    "health": { "hp": 100 },
    "skills": {
      "attack_speed": {
        "level": 6,
        "xp": 42,
        "spent_points": 2,
        "chosen": { "light_grip": 2 }
      }
    },
    "total_level": {
      "value": 12,
      "chosen_total_opts": []
    }
  }
}
```

## J) First playable acceptance checks
- Player moves (WASD) and aims at mouse
- Enemies spawn, can be damaged
- Left click attacks (hitbox) and grants attack_speed XP
- Movement grants movement_speed XP based on distance
- Skill menu (Tab) shows skills and optimizer points; spending a point modifies stats
- Total Level updates and displays on HUD
- F5 saves, F9 loads
