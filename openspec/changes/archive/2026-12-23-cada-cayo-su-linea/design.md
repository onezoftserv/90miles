## Reference games

- **DCSS** (`notes.cc`, `NOTE_DUNGEON_LEVEL_CHANGE` and `NOTE_SEEN_FEAT`): the notes of a dead character name the places reached, which is why two of them read like two different trips. Borrowed: a place has its own entry. Rejected: one line of log for everything that happens.
- **Shattered Pixel Dungeon** (`journal/Notes.java`, `Landmark`): the journal keeps the landmarks of each depth. Borrowed: what makes this level different is what gets written. The rest is a map aid, and "Lo visto" is ours.
- **Brogue CE** (`Globals.c`, `levelFeelings`): a sentence on arriving at two special depths. Borrowed: it is said on arrival, once.
- **Don't Starve Together** (wiki page "Quotes"): a character has something of their own to say about each thing they look at, and that is most of what makes them somebody. Borrowed: the player's voice about the place in front of them. Nothing of its text.

## Decisions

- **The cay's key is the one the profile counts by** (`LoVisto.key_of`, "isle_reef_traps.hoyo"), and it is also the name of the pool. A cay with no pool reads the stop's lines as before, so a new one breaks nothing.
- **First time first.** A cay never written about goes before the worn raft and the night: those can be said on any trip. A dead teammate still goes before everything.
- **Then what is left of the cay, then the stop's eight, then the one read longest ago.** With exactly one player that gives at least ten visits to a cay with no line twice.
- **By slot among the cay's lines**, so two players side by side write different ones.
- **What the line may know**: only what is there on arriving. No line gives away what kills there.
- **The page on the sandbar was sent back by the sea.** The next run reads this run's last line on the first island, where "este cayo" is another one. The frame says so ("que devolvió la mar") and the lines stay whole.
- **The line is kept with the arrival.** A run left at night on a cay reached by day would write a night line on going back, so the file of the run takes the libreta again once the island has its line.
- **The profile's memory of read lines (`Perfil.MAX_READ`) holds every line that takes turns**; a test says so, for whoever adds more.
- **Fun**, with the system and daily life as the target: the bank that opens when it likes, the pothole that is not on my street, the coffee cut with peas.
- **Solo**: every test has exactly one player offline; the libreta is each player's own in co-op.
