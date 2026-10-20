# Platform layout

A platform doesn't fill its cell. It gets a random size and a random spot inside the cell, so the world
doesn't look like a chessboard. A few rules keep every platform reachable.

## Size and position

- Each side is between `min_platform_side` and the space left in the cell.
- A platform always keeps at least `min_edge_distance` from its cell border, so platforms in
  unconnected cells never touch.

## Gaps you can always cross

Two sides are special: the side facing the exit and the side facing where the player came from.
On those sides:

- the gap to the cell border is between `min_link_distance` and `max_edge_distance`;
- the platform leans toward that border, so short walks are common and full jumps are rarer.

The gap between two connected platforms is the sum of both sides' gaps, so it is never more than
`2 × max_edge_distance`. Keep that at or below the player's jump distance, about 4.6 with the default
movement settings.

## Height

Each platform's height is a random value between -0.6 and 0.6. The player's jump rises about 1.03,
so nearly every climb is possible.
