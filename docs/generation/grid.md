# The grid

The world is divided into square cells of `cell_size` units. A cell `(x, y)` sits at world position
`(x * cell_size, 0, y * cell_size)`.

## Reservations

A cell is either free or reserved by a platform. Platforms reserve cells **before** they exist, so
two platforms can never plan into the same space:

- a still platform reserves its own cell;
- a moving platform reserves every cell on its route;
- every platform also reserves its exit cell for the platform that will spawn there.

This is what lets platforms "know" about each other. A platform only picks exits and routes through
free cells.

## Dead ends

If every neighbour of a platform is already reserved, it gets no exit and no action item for one. Later, dead ends
will be where the world grows vertically. That isn't designed yet.

## Seeing the grid

Turn on `debug_grid` on the root node to draw the cell borders in red.
