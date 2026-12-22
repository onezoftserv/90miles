# Design

## Decisions

- **D1 Fewer steps, not none.** A look that steps now and then stays right on its own, with no state to repair when it comes back into view. The step is given the whole time since the last one.
- **D2 The screen, not the player.** The test is the viewport's own transform, so a camera that watches a teammate or a crossing works the same.
- **D3 96 px of margin.** In the 0.125 s between two steps nothing in the game crosses that far, so a creature is already drawn every frame when it comes onto the screen.
- **Rejected: a VisibleOnScreenNotifier2D.** It needs a rectangle for each creature and never fires without a renderer, so headless tests could not cover it.

## Measured

Same container, seed 1, headless, reef 6 at 22:00 with four players, run one after the other: creature looks 2.62 ms a frame before and 0.65 ms after; all scripts 20.7 ms and 16.9 ms.

## Reference games

No mechanic is designed here, so Shattered Pixel Dungeon, Brogue CE, DCSS and Don't Starve Together were not consulted.
