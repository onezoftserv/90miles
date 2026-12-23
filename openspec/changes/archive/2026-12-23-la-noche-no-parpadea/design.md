## Reference games

- **Shattered Pixel Dungeon**: `effects/FloatingText.java` draws its words in a camera over the fog (`tiles/FogOfWar.java`), so the fog never touches them. Same end by another road: our plates are drawn in the world, so the dark has to be cut away under them.
- **Brogue CE** and **DCSS**: words go in a message log beside the map (`message` in `IO.c`; `mpr` in `message.cc`), never over dark ground. Nothing to borrow.
- **Don't Starve Together**: what a character says is written on the HUD layer, over the night (wiki, "Darkness" and "Charlie"). Rejected here: our bubbles live in the world, with a tail on the speaker, and are moved aside from the HUD's windows.

## Decisions

1. **The dark lets go by the square of the plate's strength.** With the plate half gone the ground behind already shows through it, so the dark must be back sooner than the plate leaves; by the plain strength a pale window was still seen.
2. **`NightDarkness` runs late in the frame (priority 10).** The bodies, the camera and the bubbles move at priorities from -21 to 2. No need to hold a plate's place from one frame to the next.
3. **The beam's pools stand twice as close** (1.25 tiles, half their radius) and up to 32 lights are drawn, so the band has straight sides on a sea full of rocks too. A band of its own in the shader was not worth a second kind of light.

## Risks

- The dark is drawn from the same frame as everything else, so the player's own light no longer trails a step behind them either.
