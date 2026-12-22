# Design

## Decisions

- **D1 Three people.** A palm fills 80×88 px, about 60 wide and 80 to 88 tall, beside a person of 28. The crown starts well over a person's head, so whoever walks under it is seen, and only its fronds, 40 px up and more, cover the ground behind. Taller would hang the crown so far north of its foot that nothing on the screen says which trunk it belongs to.
- **D2 The foot does not move.** Every tree stands on the same pixel its old picture did, the middle of its cell, and blocks the same one tile or nothing. The climb, the count of coconuts and the manchineel's circle are untouched.
- **D3 A look has a crown of its own.** All looks used to share one crown so that the overlays fitted, which is why every palm in a row was the same tree. Now `structure_art.tres` holds, for each look, how far its crown is from the first look's (`palm_crowns`), and the coconuts, the nest and the gull's feet move by it. Rejected: overlays drawn for each look (nine more pictures that say the same thing).
- **D4 The gull asks the palm.** A perched gull's position is its palm's foot. Its look finds the drawn palm there (the `palm_look` group) and stands on that palm's own nest point, lean included. With none drawn it stands `perch_lift_px` up. A crown is 68 px up and a gull flies at 15, so its feet glide between the two in 0.3 s.
- **D5 See-through, one node a palm.** `SeeThrough` sits on the trunk's sprite, and the coconuts and the nest wear the same material, so all three open together. It is loaded by path: naming the class would load the site scenes in a cycle. A creature that is a tree says so in its data (`see_through`). A gull up in its nest opens nothing at the trunk's foot, or every nest palm would have a hole in the palm in front of it.
- **D6 The shade does not lie.** A palm gives no shade in play, so no big crown shadow is drawn on the sand: a player would stand in it for relief from the sun. The two-tile soft shade that once lay under the raft site goes under the foot, a little to the right, since the light is from the top left.
- **D7 The growth keeps clear one more row.** Trees are four and a half cells high, so `GrowthRule.COVER_ROWS` is 3: no tree grows where its crown would cover a thing of play up to three rows behind it. The count of trees stays within what the spec asks.
- **D8 Painted by code.** A frond, a bough and a root are each a curve with leaves on it. `plants.py` grows them from a handful of shapes, in the master palette's letters, and gives the same bytes every run. The low plants have no outline: grass at a person's feet belongs to the ground.
- **D9 The mahogany.** The dry patch in the mangrove tells of "caobas viejas", so the hammock's second tree is a mahogany and no longer a júcaro. The hicaco and the tall bush become a hibiscus and a buttonwood: red flowers and a bent grey trunk tell the scrub's four apart at a glance, where the old bush and the old tall bush shared one green. The hicaco is also an item, and a bush of it that gives nothing misleads.
- **D10 The secret cay's camp.** The embers and the stub are the scene's point, and the palm in the camp now covers where they lay. They move to the lean-to's east corner. Moving the palm was the other way, but a palm is a thing to climb and embers are only a picture.
- **D11 The ending pictures.** Four of them show palms. Their feet come down so that trunk and crown are in the frame, beside the party.
- **D12 A coconut falls further.** The warning's falling coconut starts at the crown's new height, 60 px, in the same time. When and where it lands does not change.

## Reference games

The clones in `reference/` are not on this machine; what follows is from the project's own notes and the public descriptions of those games, and only ideas are taken.

- **Don't Starve Together** (wiki pages "Evergreen", "Palmcone Tree", "Birds"; `docs/REFERENCE_DST.md`): borrowed, that a tree is several times a person's height on a thin trunk with its leaves high up, so a forest is walked under and not round; and that a tree comes in a few shapes, so no grove repeats. Rejected: growth in stages and chopping, which its survival needs and a run of days does not; and its hand-inked look.
- **Shattered Pixel Dungeon**: borrowed, that a tall thing keeps a one-tile foot and its top is drawn over the row behind. Rejected: plants the size of a tile, which is where this game's trees came from.
- **Brogue CE**: borrowed, that foliage stops hiding whoever stands in it, on their own screen. Ours opens a circle and stays standing; there the leaves are trampled.
- **DCSS**: its trees are walls, one tile each, that close a view. Rejected: here no tree blocks sight or a path, since they are drawing only.
