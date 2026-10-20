# Moving platforms

Any platform has a `moving_chance` of being a moving one. It spawns like a normal platform, then
carries the player to a destination somewhere nearby.

## Picking a route

1. Look at every cell within `moving_radius` of the start (radius 2 = a 5×5 square).
2. Find all the cells the platform can reach by travelling only through free cells.
3. Pick one of them at random as the destination, and take the shortest path there.
4. Reserve the whole route, plus an exit cell next to the destination.

If no cell is reachable, the platform simply stays still.

## Riding

- The platform waits until the player lands on it, then travels to the other end of its route at
  `moving_speed`.
- It **shuttles**: land on it again while it's idle and it goes back.
- The gateway appears the first time it reaches the destination, on the side facing the exit.

The platform keeps the same position inside every cell it passes through. That means the gap rules
from [platform layout](platform-layout.md) hold at both ends of the route.
