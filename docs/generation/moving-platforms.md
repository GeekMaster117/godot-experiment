# Moving platforms

Any platform has a `moving_chance` of being a moving one. It looks exactly like a still platform,
with one action item on an edge, until the player touches that item.

## Picking a route

1. Look at every cell within `moving_radius` of the start (radius 2 = a 5×5 square).
2. Find all the cells the platform can reach by travelling only through free cells.
3. Pick one of them at random as the destination, and take the shortest path there.
4. Reserve the whole route, plus an exit cell next to the destination.

If no cell is reachable, the platform simply stays still.

## Riding

1. Its action item sits on the edge facing the first step of the route, so it looks like any other
   platform's item. Touching it starts the trip at `moving_speed`.
2. After every trip the move item comes back, and touching it sends the platform to the other end.
3. A second item sits on the side facing the exit. It's only live while the platform is parked at its
   destination, right next to the exit cell. It's disabled while moving or at the start. Touching it
   generates the next platform, once. The two items never share an edge.

An item that reappears while the player is standing in it waits until they step out, so it never
fires by accident.

The platform keeps the same position inside every cell it passes through. That means the gap rules
from [platform layout](platform-layout.md) hold at both ends of the route.
