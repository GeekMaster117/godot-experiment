# Fun comes first

Every change to this game must make it more fun, or protect the fun it already has. This overrides
convenience, tidiness and scope. If a change makes the game less fun, it is wrong, even if it is "correct".

Fun here means:
- **Chaos with rules.** Randomness should surprise the player, but it must come from rules they can learn.
- **Emergence.** Prefer simple systems that interact over scripted moments. The best moments should
  happen without anyone planning them.
- **Surprise, never betrayal.** The player should hit things they didn't expect, never things that feel
  cheap: no unreachable gaps, no unavoidable falls, no unreadable hazards.
- **Challenging but fair.** Every challenge must be beatable with the player's real abilities
  (jump distance, speed). Difficulty comes from choices and timing, not from luck.

Before proposing or making any change, say how it affects the fun. If a change trades fun for
something else, flag it and ask before doing it.

## Code principles
- DRY and SOLID; no god files, no redundant code.
- Comments only where essential, at most 2 lines; shorter is better.
- Efficient in performance, latency and memory.
- Readable at a glance. Docs are written for humans; split a doc that grows large into a folder of files.
- Docs live in `docs/`. Update them in the same change as the code they describe.
