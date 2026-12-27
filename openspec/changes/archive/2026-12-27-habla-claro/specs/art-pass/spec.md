## MODIFIED Requirements

### Requirement: Ending picture art
The endings' pictures SHALL be drawn from the game's own art: the terrain art for the ground, the structure and creature art for props, the people's composed looks, and these pieces painted in master palette colours at the size of the people beside them, rimmed in the dark tones as scenery: a white plastic chair (18×21, its back at a standing person's shoulder, no wider than the person, its two arms apart from its seat), a public phone under a hood on a post with no maker's mark (24×38, taller than a person, its handset within their reach), a pier of planks between roped posts (48×112, wide enough for two), the cutter's deck from above (336×92, wider than the picture, with no number, flag or insignia), and six small things left on chairs (a dented metal flask, a scratched internet card, a straw hat, the signed baseball, and Yunior's phone dead or charged, 16×16 each with an item icon's black edge). Bare footprints and the coast's lights are drawn by code. A thing left on a chair SHALL lie inside the chair's own outline and leave the top of its back and both arms in sight. The chairs SHALL stand clear of each other, of the party and of the caption written over the picture, and whole inside it, up to ten of them. Each picture is data (`EndingArtData` in `game/assets/art/endings/`): its ground rows and their terrains, its tint, its props and where the people stand. The picture SHALL never change the simulation.

#### Scenario: Every ending has its picture
- **GIVEN** the endings
- **WHEN** their pictures load
- **THEN** each has ground rows of one width whose glyphs all name a terrain, a tint, and a place for the party, and every prop names a texture

#### Scenario: A solo player who lost everybody
- **GIVEN** one offline player who lands alone after losing all nine companions
- **WHEN** Los que llegamos draws its picture
- **THEN** nine chairs stand in a row, every one whole in the picture and clear of the player, each with what its owner left on it where they left something

#### Scenario: The call
- **GIVEN** one offline player at the end of Solo
- **WHEN** the picture is drawn
- **THEN** the phone's hood shows whole above their head, with its handset in sight and close enough to take
