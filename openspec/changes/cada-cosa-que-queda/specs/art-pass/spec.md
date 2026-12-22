## ADDED Requirements

### Requirement: Icons that need no name
An item icon SHALL be known without reading its name, on sand and in the bag's slot, at its real size: one silhouette, light from the top left, at least three tones and one telling detail. Items of a family SHALL share a body and differ in what a player has to tell apart: the glasses of rain water, sea water, distilled water and milordo are one glass with different things in it and beside it; the pot's stews are one bowl with different things on top; a net and a tangled net, a clean and a dirty baseball, ripe and green sea grapes, raw and roasted eggs, one feather and several, an empty and a full cooler keep their family and change enough to be told apart at a glance. Writing on an icon SHALL read nothing. A cross on a medicine SHALL be green: the red cross is an emblem protected by law. The icons are painted by a tool from the master palette, from no outside pack. Drawing only: a solo player sees the same icons.

#### Scenario: Rain or sea
- **GIVEN** a solo player with a glass of rain water and a glass of sea water in the bag
- **WHEN** they look at the two slots
- **THEN** both show the same glass, and the sea's water is darker and has a fish in it

#### Scenario: One bowl
- **GIVEN** the icons of the plain, the salted and the seasoned stew
- **WHEN** their bowls are read
- **THEN** the bowl is the same, pixel for pixel, and only what is on top differs

#### Scenario: A medicine
- **GIVEN** a solo player with the expired pills, the clinic's prescription or a homemade suero in the bag
- **WHEN** they look at its slot
- **THEN** its cross is green, and no red cross shows on it

#### Scenario: A row that does not fit
- **GIVEN** an icon written with a row of thirteen letters
- **WHEN** the painter reads it
- **THEN** it stops and names the row, and writes nothing

### Requirement: The officers' portraits
Captain Rodríguez and Lieutenant Delgado SHALL each have a 32×32 bust in the master palette with a closed black edge: shoulders that reach the sides, the bust running off the foot of the frame, a face modelled in light from the top left, and an expression of their own, his tired and hers awake. Neither resembles a real person, and neither carries a real insignia, rank mark, flag or lettering. A solo player sees the same portraits.

#### Scenario: A solo player is caught
- **GIVEN** one offline player in front of Captain Rodríguez
- **WHEN** his line shows in the talk panel
- **THEN** his portrait fills the panel's frame from side to side, cap and moustache clear at twice its size

## MODIFIED Requirements

### Requirement: Ending picture art
The endings' pictures SHALL be drawn from the game's own art: the terrain art for the ground, the structure and creature art for props, the people's composed looks, and these pieces painted in master palette colours at the size of the people beside them, rimmed in the dark tones as scenery: a white plastic chair (18×21, its back at a standing person's shoulder, no wider than the person, its two arms apart from its seat), a public phone under a hood on a post with no maker's mark (24×38, taller than a person, its handset within their reach), a pier of planks between roped posts (48×112, wide enough for two), the cutter's deck from above (336×92, wider than the picture, with no number, flag or insignia), and six small things left on chairs (a dented metal flask, a scratched internet card, a cap, the signed baseball, and Yunior's phone dead or charged, 16×16 each with an item icon's black edge). Bare footprints and the coast's lights are drawn by code. A thing left on a chair SHALL lie inside the chair's own outline and leave the top of its back and both arms in sight. The chairs SHALL stand clear of each other, of the party and of the caption written over the picture, and whole inside it, up to ten of them. Each picture is data (`EndingArtData` in `game/assets/art/endings/`): its ground rows and their terrains, its tint, its props and where the people stand. The picture SHALL never change the simulation.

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

### Requirement: Credits list every pack used
`game/assets/CREDITS.md` and the game's credits data SHALL list every pack and recording whose files are tracked, with pack, author, licence, source and whether the files were modified, and no pack whose last file left, and the data SHALL list the engine. Each CC-BY pack SHALL carry its required wording: "DawnLike" by DragonDePlatino with the palette by DawnBringer; "Tiny, Tiny Heroes - Animals" by Kacper Woźniak (thkaspar).

#### Scenario: Every CC-BY pack credited
- **GIVEN** tracked files from DawnLike and Tiny, Tiny Heroes - Animals
- **WHEN** the credits check compares the `License.txt` files with the credits data and `CREDITS.md`
- **THEN** each of the two has an entry in both with its author, "CC BY 4.0" and its source page, and the check passes

#### Scenario: A CC-BY pack without its credit
- **GIVEN** a tracked folder whose `License.txt` says CC BY and no credits entry for that pack
- **WHEN** the credits check runs
- **THEN** it fails and names the pack

#### Scenario: The recordings
- **GIVEN** the three Freesound recordings the game plays
- **WHEN** the credits check reads the sounds' `License.txt` files
- **THEN** each has an entry with its author and its page

### Requirement: Credits screen
The title screen SHALL offer *Créditos*, a screen that shows every credits entry in Spanish, the CC-BY entries first, then the CC0 packs and the OFL font. Each CC-BY entry gives its author, "CC BY 4.0" and its source page, under a heading that gives the licence's address once (`https://creativecommons.org/licenses/by/4.0/`). The text is the small font at 8 px, readable at 640×360. The list scrolls when longer than the screen, with a cue while more of it lies below, and the screen returns to the title on back or Esc. It needs no network: a solo player, offline, reaches it from the title.

#### Scenario: A solo player reads the credits
- **GIVEN** the title screen, offline, with no session
- **WHEN** the player presses *Créditos*
- **THEN** the screen lists DawnLike (DragonDePlatino, paleta de DawnBringer) and Tiny, Tiny Heroes - Animals (Kacper Woźniak), each with "CC BY 4.0" and its source page, under a heading with the licence's address, above the CC0 packs; no network port is opened, and Esc returns to the title

#### Scenario: The address once
- **GIVEN** the credits screen
- **WHEN** its text is read top to bottom
- **THEN** `https://creativecommons.org/licenses/by/4.0/` appears exactly once

#### Scenario: More below
- **GIVEN** the credits screen at the top of a list longer than its view
- **WHEN** it is drawn
- **THEN** "▼ Más abajo" shows under the list, and it is gone once the list is scrolled to its end
