## Decisions

- **D1. The map works on the first island that hides something, not on island 1.** The docs say "one route on island 1". The sandbar knows its raft from the start and shows the swim as soon as the sky clears, so on most runs the keepsake would do nothing. It waits, unspent, for an island with a route still hidden.
- **D2. It waits 15 s.** Routes seen from the landing are found by themselves in the first seconds; the map must not be spent on one of those.
- **D3. It shows the last hidden route in the order offered.** Rolled carriers are offered after the island's own routes, so the map favours the rare one. Rejected: showing them all (that is Tomás's gift as a companion).
- **D4. The ball belongs to Yusnavy, not Yunior.** `docs/CHARACTERS.md` gives it to the pitcher; `docs/ITEMS.md` said Yunior. It is a keepsake of the pitcher.
- **D5. The ball is caught, not spent.** Keepsakes are never lost except by death. Once a day per player is the cap, as with the botija.
- **D6. The cassette names a style, not a band.** No real people in the game. It carries its own little player, so it needs no radio and no loose battery (the docs asked for both: two more slots for a comfort, and the radio is a rare find). The batteries hold one song a day, which is the limit in the player's words.
- **D7. The tape reuses Sabor's song.** The son's listeners, sync, sound and the dogs' calm are all read from the holder's Sabor node, which every body has. A tape starts the song without touching the meter, so the Músico stays better: he plays every time his Sabor allows, and the two higher songs are his alone.
- **D8. "Plays songs" is a perk.** The botija asked for the Músico by name. It now asks for the perk `PLAYS_SONGS`, which the Músico's background holds and the cassette grants.
- **D9. A profile count for each kind.** `family_<n>`, `landed_as_<background>`, `npc_landed_<id>`, local to each peer like the others. A seed or an off-graph cay changes nothing here.

## References

- **Shattered Pixel Dungeon**: `Trinket` items (small permanent-feeling perks chosen by the player, one line each) for keeping each effect to one sentence. Rejected: upgrading them.
- **Brogue CE**: magic mapping (`Items.c`, `readScroll`) shows the secret doors of a whole level; borrowed the idea of a map that reveals what sight has not found, cut to one route.
- **DCSS**: nothing carries between games there. Nothing borrowed.
- **Don't Starve Together** (wiki pages "Map Scroll", "Phonograph"): a map piece as an item that fills in someone's map, and a music player anybody can use. Rejected: the phonograph's need for separate records.
