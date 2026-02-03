# ChatGPT Codex Prompt (copy/paste)

You are ChatGPT Codex. Generate a Godot 4.x project scaffold in GDScript for a 2D top-down game with:
- variable timestep for cooldown/timers (use delta time),
- component-based architecture,
- data-driven definitions loaded from JSON,
- local save/load to user://savegame.json (versioned),
- basic movement + aiming + combat + skills + optimizers + total level.

OUTPUT FORMAT REQUIREMENTS:
1) Provide a file-by-file output. For each file, print:
   - A header line: "FILE: <path>"
   - Then a fenced code block with the full contents.
2) Also include a FILE: README_SETUP.md with step-by-step editor wiring instructions:
   - InputMap actions to add and their keys/buttons
   - Autoload singletons to add and their paths
   - Which scenes to create and node trees
   - Which scripts to attach to which nodes
3) Keep everything minimal but runnable. Use placeholder sprites/shapes (Sprite2D with default texture or ColorRect-like visuals).
4) Use typed GDScript where reasonable. Add brief comments for clarity.
5) Do not implement advanced AI or “auto-attack overrides movement” yet. Keep target selection simple (nearest enemy in range) and attacks triggered by left click.
6) Implement the optimizer system rules: skill cap 60, optimizer points earned floor(level/3), max 10 unique optimizers per skill, each optimizer rank 1..2, total points at cap = 20.
7) Implement Total Level computation:
   For each skill i:
     C_i = 0.75*(L_i/60) + 0.25*(P_i/20)
   TotalLevel = floor(100 * average(C_i))
8) Include a minimal UI:
   - HUD shows HP + Total Level + (at least) Attack Speed level/xp
   - SkillMenu (Tab) lists all skills with level/xp/points available; selecting a skill opens OptimizerPicker
   - OptimizerPicker lets the player spend points on that skill’s optimizers (rank up and new selection)
9) Include enemies:
   - Spawn 3 enemies in World.tscn near player
   - Enemies have Health; optionally move slowly toward player if close, otherwise idle
10) Save/Load:
   - F5 saves, F9 loads
   - Persist position, hp, all skills (level/xp/spent points/chosen optimizers), computed total level
   - Include "version": 1 in save

FOUNDATION BLUEPRINT TO IMPLEMENT:

FOLDER STRUCTURE (create these files):
res://data/db/game_data.json
res://scenes/main/Main.tscn
res://scenes/world/World.tscn
res://scenes/entities/player/Player.tscn
res://scenes/entities/enemy/EnemyBasic.tscn
res://scenes/entities/hitboxes/MeleeHitbox.tscn
res://scenes/ui/HUD.tscn
res://scenes/ui/SkillMenu.tscn
res://scenes/ui/OptimizerPicker.tscn

Scripts:
res://scripts/core/Constants.gd
res://scripts/core/Game.gd              (autoload)
res://scripts/core/DataRegistry.gd      (autoload)
res://scripts/core/SaveManager.gd       (autoload)
res://scripts/core/EventBus.gd          (autoload)

Gameplay:
res://scripts/gameplay/Modifier.gd
res://scripts/gameplay/StatBlock.gd
res://scripts/gameplay/SkillProgress.gd
res://scripts/gameplay/TotalLevel.gd
res://scripts/gameplay/Targeting.gd

Components:
res://scripts/components/MovementComponent.gd
res://scripts/components/AimComponent.gd
res://scripts/components/AggroSensorComponent.gd
res://scripts/components/CombatComponent.gd
res://scripts/components/HealthComponent.gd
res://scripts/components/StatsComponent.gd
res://scripts/components/SkillsComponent.gd

UI scripts:
res://scripts/ui/HUD.gd
res://scripts/ui/SkillMenu.gd
res://scripts/ui/OptimizerPicker.gd

INPUTMAP ACTIONS:
- move_up (W), move_down (S), move_left (A), move_right (D)
- attack (Mouse Left)
- open_skills (Tab)
- save_game (F5)
- load_game (F9)

SCENE COMPOSITION:
Player.tscn root CharacterBody2D, with children:
- Sprite2D, CollisionShape2D
- Node "Components" containing nodes with these scripts:
  MovementComponent, AimComponent, StatsComponent, HealthComponent, SkillsComponent, AggroSensorComponent, CombatComponent
- Marker2D "HitboxSpawn" in front of player

EnemyBasic.tscn root CharacterBody2D, with:
- Sprite2D, CollisionShape2D
- Health (can be a HealthComponent node or script)
- Simple AI (script on root is fine): if player within 200 px, move toward player at slow speed

MeleeHitbox.tscn root Area2D with CollisionShape2D:
- Has lifetime (e.g. 0.12s)
- Damages EnemyBasic on overlap once per spawn
- Reports hits to the Player's SkillsComponent so XP can be awarded

DATA-DRIVEN JSON (game_data.json) REQUIREMENTS:
- Define base stats for player: move_speed, attack_speed, attack_damage, crit_chance, crit_multiplier, max_hp
- Define skill list (IDs exactly):
  attack_speed, attack_damage, attack_crit, defense, voodoo, health, enchanting, blacksmithing, cooking, mining, movement_speed
- Each skill has xp_curve {B,A,Q} and an optimizers list.
- Include at minimum:
  - For attack_speed: 3 optimizers with STAT_MOD effects affecting attack_speed (add_pct)
  - For attack_damage: 1 optimizer affecting attack_damage
  - For movement_speed: 1 optimizer affecting move_speed
  (The system must support expanding to 20 optimizers per skill later without code changes.)

SKILL XP HOOKS (implement minimal):
- Award Attack Speed XP when player hits an enemy (base xp 5 per hit, 20 on kill)
- Award Movement Speed XP based on distance traveled (e.g. 1 XP per 64 pixels)
- Implement the generic leveling loop using the xp_curve formula:
    XP_to_next(L) = ceil(B + A*L + Q*L^2) for L=1..59
  cap at 60.

STAT + MODIFIER RULES:
- StatBlock holds base stats and a list of Modifiers
- Modifier: stat_id, op (flat/add_pct/mul_pct), value, source_id
- Final stat evaluation:
  base + flat_add, then * (1 + sum(add_pct)), then * product(1 + mul_pct)
- When optimizers change, clear modifiers with source_id prefix "opt_<skill_id>" and reapply.

TOTAL LEVEL:
- Compute L_i and P_i (spent points) for each defined skill
- TotalLevel = floor(100 * average(C_i))
- Show total level in HUD

SAVE/LOAD:
- SaveManager.save_game(player) writes JSON with version=1
- SaveManager.load_game() returns dict
- Player/SkillsComponent apply loaded data
- Provide F5/F9 wiring in Game.gd

Deliver a runnable scaffold. Include README_SETUP.md with exact editor steps to assemble scenes and add autoloads and inputs.
