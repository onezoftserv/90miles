# Design

## Decisions

- **D1 Size is read against a person.** A person is 16×28 px and about 1.7 m tall, so 1 m is about 16 px. Taken strictly a shark would be 32 px and a whale 200, so length is true up to about two metres and is squeezed above that: reef shark 32, bull shark 40, hammerhead 44, crocodile 56, dolphins 28 each, tiger 72, whale 160. Small ones are drawn a little bigger than true, because a rat of 4 px says nothing. The order always holds: rat < hutía < iguana < dog < reef shark < bull shark < tiger < whale.
- **D2 The picture may leave the footprint.** The creature's cell in the rules does not change. The picture is anchored on it by `foot_px` or `water_line_px`, as people are on theirs.
- **D3 The body shows under the line.** `under_water` on the art entry is how much of the body shows below the water line. 0 keeps the old cut, and people keep it, since they paddle upright. The water's colour is laid over that part, so a sunk body never reads as a thing on the surface. Rejected: drawing the sunk part lighter in the sheets, because the same animal swims in the lagoon and in the deep.
- **D4 Under the deck.** On a crossing a body that shows is drawn at the depth a swimmer behind the raft already has (`PlayerLook.UNDER_DECK_Z`): over the sea, under the boards. The part above the line keeps off the deck as before. On an island nothing changes: there is no deck, and the creature sorts by its foot.
- **D5 Foam drifts in the shader.** The foam on the line is a row with gaps of 2 px every 8, moving a whole pixel at a time. A solid bar read as a plank, and gaps drawn into the sheet would jump with each frame.
- **D6 Foam has no outline.** `docs/ART_RULES.md` says so. The outline step coloured every open pixel, so drops beside a leaping fish became black dots. A group of up to 16 pixels, all in the two foam colours and touching nothing else, is now left alone, by the tool and by the test, with one rule in both.
- **D7 One painter with parts.** `beasts.py` has a few parts (tapered body, leg with two joints, wing, fin) placed by hand per animal and per frame. A shared part keeps the light on the same side and the outline the same width; the hand placing keeps a pelican from being a big gull. Same bytes on every run.
- **D8 Four frames.** At most four different frames an animation, as `ArtTuning` says. More would cost sheet size and nothing at 5 to 10 frames a second.
- **D9 The whale's place.** It is 160 px long and used to ride 3.5 tiles off the side, which put its jaw over the deck. 5.5 tiles keeps it clear and still on the screen. It is not a rule of play: its wake comes from its pass, not from where it is drawn.

## Reference games

- **Don't Starve Together** (wiki pages "Shark", "Rockjaw", "Hound", "Bird"; `docs/REFERENCE_DST.md`): borrowed, that a big fish under a boat is seen as a dark shape in the water before it comes up, so the water itself gives the warning; and that each beast has a silhouette of its own at a glance. Rejected: its hand-inked line and its view.
- **Shattered Pixel Dungeon** (`PiranhaSprite.java`, `PiranhaSprite()`; `RatSprite.java`): borrowed, that a water animal has no drop shadow and that a small sheet with few frames is enough when each pose is clear. Rejected: one side view for every direction, because our sharks are read by where they head.
- **DCSS** (`tilepick.cc`, `tileidx_monster_base(..., in_water)`; `tileweb.cc`, `send_doll(..., submerged, ...)`): borrowed, that being in the water is a property of how a tile is drawn, not another picture: one flag, one mask. Here it is `under_water` and one shader. Rejected: a static cut at a fixed height for all; each animal has its own line.
- **Brogue CE** (`Monsters.c`, `monsterIsHidden()`): borrowed, that what is under the surface is not the same as what is absent: the player is told something is there. In Brogue a submerged eel is hidden; here the rules decide who is hidden (`hidden` frames) and the drawing never shows more than they allow.
