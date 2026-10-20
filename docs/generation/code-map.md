# Code map

All generation code is in `scripts/generation/`.

| Script | Job |
|---|---|
| `generationMain.gd` | Starts the world and connects everything. Attached to the root node. |
| `generationSettings.gd` | Every tuning value, editable in the Inspector. |
| `worldGrid.gd` | Which cells are reserved, cell-to-world positions, the seed, route finding. |
| `platformLayout.gd` | Plans a platform as data: size, position, exit, route. Creates no nodes. |
| `platformData.gd` | The plan for one platform. |
| `platformFactory.gd` | Turns a plan into nodes, reserves its cells, and wires up its action items. |
| `actionItem.gd` | The yellow trigger box. It only signals `triggered`; the factory decides what that does. |
| `movingPlatform.gd` | Moves the platform along its route when `travel()` is called. |
| `lineMesh.gd` | Draws outlines (action items, grid lines). |
| `gridDebug.gd` | The red debug grid. |

## What happens when you touch an exit item

The item emits `triggered` → `platformFactory` emits `next_requested` → `generationMain` asks
`platformLayout` to plan the platform in the exit cell → `platformFactory` builds it → it's added to
the scene.
