## ADDED Requirements

### Requirement: Ending picture art
The endings' pictures SHALL be drawn from the game's own art: the terrain art for the ground, the structure and creature art for props, the people's composed looks, and these hand-drawn pieces in master palette colours, rimmed in the dark tones as scenery: a white plastic chair (16×16), a public phone box on a post with no maker's mark (16×32), a plank pier with posts (48×112), the cutter's deck from above (208×80), a bare footprint (8×8), the coast's lights (320×8), and four small things left on chairs (a dented metal flask, a scratched internet card, a cap and a stitched baseball, 16×16 each). Each picture is data (`EndingArtData` in `game/assets/art/endings/`): its ground rows and their terrains, its tint, its props and where the people stand. The picture SHALL never change the simulation.

#### Scenario: Every ending has its picture
- **GIVEN** the five endings
- **WHEN** their pictures load
- **THEN** each has ground rows of one width whose glyphs all name a terrain, a tint, and a place for the party, and every prop names a texture
