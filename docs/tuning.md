# Tuning the world

Select the root `Node3D` in `node_3d.tscn`. World options are on the node itself, and generation
values are inside its `settings` resource.

## Root node

| Setting | Default | Effect |
|---|---|---|
| `world_seed` | -1 | Same seed = same world. -1 picks a random seed each run. |
| `debug_grid` | on | Draw cell borders in red. |
| `debug_grid_radius` | 10 | How many cells the debug grid covers in each direction. |

## Generation settings

| Setting | Default | Effect |
|---|---|---|
| `cell_size` | 16 | Size of a grid cell. Bigger cells give platforms more room to vary. |
| `min_platform_side` | 3 | Smallest a platform side can be. |
| `min_edge_distance` | 1 | Space between a platform and its cell border. |
| `min_link_distance` | 0 | Smallest gap on connected sides. 0 lets platforms touch. |
| `max_edge_distance` | 2.25 | Largest gap on connected sides. Keep it at half the jump distance or less. |
| `moving_chance` | 0.2 | Chance a platform moves (0 to 1). |
| `moving_radius` | 2 | How far a moving platform can travel: 2 = 5×5 cells, 5 = 11×11. |
| `moving_speed` | 4 | Moving platform speed, in units per second. |

The defaults above are the script values. The scene currently overrides `cell_size` (10) and
`min_edge_distance` (0.3).

## Camera

The camera trails the player with inertia, so motion (including platform rides) is visible. These
settings are on the `Camera3D`.

| Setting | Default | Effect |
|---|---|---|
| `follow_stiffness` | 5 | How fast the camera catches up sideways. Higher = tighter, less lag. |
| `vertical_stiffness` | 10 | Same, for jumps and falls. Kept stiffer so the camera doesn't bob much. |
| `max_drift` | 3 | Furthest the player can slide from screen center. Keeps fast rides readable. |

If players report motion sickness, raise both stiffness values (try 10 and 100) and lower `max_drift`
to about 1.5.

## Player

The player's `move_speed`, `jump_velocity` and `turn_speed` are on the `CharacterBody3D`. If you
change speed or jump, update `max_edge_distance` too. Jump distance is about
`move_speed × 2 × jump_velocity / gravity`.
