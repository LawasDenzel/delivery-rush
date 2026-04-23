# Delivery Rush

A minimal first-person time-based delivery game built in Godot.

## How to open the project

1. Open Godot 4.2 or newer.
2. Click **Import** on the Project Manager and select the `project.godot` file in this folder.
3. Click **Import & Edit**. Godot will generate `.uid` files on first open — that's normal.
4. Press **F5** (or the play button) to run. If Godot asks you to pick a main scene, choose `scenes/main.tscn`.

## Controls

| Input | Action |
|-------|--------|
| W A S D | Move |
| Mouse | Look around |
| Shift | Sprint |
| Space | Jump |
| E | Pick up / Deliver (aim at the yellow package or blue drop-off pad) |
| R | Restart the level |
| Esc | Release / recapture mouse |

## How it plays

- You have 3 minutes to complete 3 deliveries.
- Yellow boxes are packages. Look at one and press **E** to pick it up. The HUD shows which destination it wants.
- Blue pads are drop-off destinations (Hotel, Cafe, Office). Stand on the right one and press **E** to deliver.
- You score 100 per delivery plus a bonus of 5 points per second of time remaining.
- Finish all deliveries before the timer hits zero to win. Otherwise you lose.

## Project structure

```
delivery_rush/
├── project.godot            # Godot project config + input map + GameManager autoload
├── icon.svg                 # Project icon
├── scenes/
│   ├── main.tscn            # The level (ground, walls, player, packages, destinations, HUD)
│   ├── player.tscn          # First-person CharacterBody3D + camera + interact raycast
│   ├── package.tscn         # Yellow pickup box
│   ├── destination.tscn     # Blue drop-off pad
│   └── hud.tscn             # CanvasLayer with time/score/deliveries + end screen
└── scripts/
    ├── game_manager.gd      # Autoload singleton — state, score, timer, signals
    ├── player.gd            # Movement, mouse look, interact raycast
    ├── package.gd           # Pickup logic, calls GameManager.pickup_package()
    ├── destination.gd       # Delivery logic, calls GameManager.try_deliver()
    ├── hud.gd               # Listens to GameManager signals, updates UI
    └── main.gd              # Counts packages and registers total with GameManager
```

## How the pieces talk to each other

- `GameManager` is an **autoload singleton** (set in `project.godot`). Any script can reference it as `GameManager`.
- It emits signals when score/time/objective changes. The HUD listens to these.
- Packages call `GameManager.pickup_package(id, target)`. Destinations call `GameManager.try_deliver(id)`.
- The player's interact raycast looks for any node with an `interact()` method, so adding new interactables is easy.

## Adding more deliveries

Open `scenes/main.tscn` in the Godot editor.

1. Under the `Packages` node, right-click → **Instantiate Child Scene** → pick `package.tscn`. Move it somewhere in the level and set its `package_id` and `target_destination` in the Inspector.
2. Under the `Destinations` node, instantiate `destination.tscn` the same way. Set its `destination_id` to match the `target_destination` of a package.
3. That's it — `main.gd` counts packages automatically and tells `GameManager` how many to expect.

## Tweaking difficulty

- `GameManager.time_limit` — total seconds (default 180).
- `GameManager.score_per_delivery` — flat points per delivery (default 100).
- `GameManager.time_bonus_multiplier` — bonus points per remaining second (default 5).
- `Player.walk_speed` / `sprint_speed` — movement speeds.

## Known limitations of this prototype

- No sound. Hooking up `AudioStreamPlayer` nodes on pickup/deliver/win/lose is a good next step.
- No minimap or waypoint arrow — you navigate by reading destination names (Hotel/Cafe/Office).
- The level is three cubes on an open plane. Dropping in a real environment (buildings, streets) is next-phase work.
- Held package isn't visually shown in hand. Adding a small box mesh parented to the camera is a good next step.

## Troubleshooting

- **"Identifier 'GameManager' not declared"** — the autoload didn't register. Go to **Project → Project Settings → Autoload**, add `res://scripts/game_manager.gd` with node name `GameManager`, enable it.
- **Mouse doesn't lock** — click inside the game window once after pressing play.
- **Player falls through the ground** — make sure the player's spawn Y in `main.tscn` is above 1.0 (it's 1.2 by default).
- **Can't interact with a package/destination** — make sure you're looking directly at it within 3 meters and pressing E.
