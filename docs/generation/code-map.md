# Code map

All generation code is in `scripts/generation/`.

| Script | Job |
|---|---|
| `generationMain.gd` | Starts the world and connects everything. Attached to the root node. |
| `generationSettings.gd` | Every tuning value, editable in the Inspector. |
| `worldGrid.gd` | Which cells are reserved, cell-to-world positions, the seed, route finding. |
| `platformLayout.gd` | Plans a platform as data: size, position, exit, route. Creates no nodes. |
| `platformData.gd` | The plan for one platform. |
| `platformFactory.gd` | Turns a plan into nodes, reserves its cells, adds gateways. |
| `movingPlatform.gd` | Detects the rider and moves the platform along its route. |
| `lineMesh.gd` | Draws outlines (gateway boxes, grid lines). |
| `gridDebug.gd` | The red debug grid. |

## What happens when you touch a gateway

`platformFactory` emits `gateway_entered` → `generationMain` asks `platformLayout` to plan the
platform in the exit cell → `platformFactory` builds it → it's added to the scene.
