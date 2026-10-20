# World generation

The world is a flat grid of square cells. Each platform lives in one cell, or in several if it moves.
Nothing exists until the player gets near it: touching an action item generates the next platform.

## The flow

1. The game starts by planning a platform in cell `(0, 0)` and places the player on it.
2. Every platform picks one **exit**, a free neighbouring cell, and reserves it straight away.
3. A yellow **action item** sits on the platform's edge facing the exit.
4. When the player touches it, the next platform is generated in the exit cell, and the process
   repeats from step 2.

## Action items

An action item is a yellow box that does something when the player touches it. Every item looks the
same, so the player can't tell what it will do:

- on a still platform it generates the next platform;
- on a moving platform it starts the ride (see [moving platforms](moving-platforms.md)).

New item types only need a new thing to connect to the item's `triggered` signal.

## Same seed, same world

Every random choice for a cell comes from `world_seed` combined with the cell's coordinates. Playing
the same seed always produces the same world, whatever order you explore it in. A seed of `-1` picks
a random one.

## Read more

- [The grid](grid.md): cells, reservations and dead ends
- [Platform layout](platform-layout.md): size, position, height and gaps
- [Moving platforms](moving-platforms.md): routes, riding and shuttling
- [Code map](code-map.md): which script does what
