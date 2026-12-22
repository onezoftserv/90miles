## Reference games

- **DCSS** (`noisy` in `shout.cc`, `monster_shout`): what alerts a monster is told by sound and by message. Borrowed: the reason is said at the moment it matters.
- **Shattered Pixel Dungeon** (`Mob.java`, `showAlert`, `Notice`): a mark over a mob that has noticed, with no reason. Rejected as too little here, where seven things bring one boat.
- **Brogue CE** (`updateMonsterState` in `Monsters.c`): scent and noise bring a monster, and only its state is shown. Rejected for the same reason.
- **Don't Starve Together** (wiki: *Hounds*, *Deerclops*): the coming is announced, never why, because nothing the player did brings them. Ours is brought by what they did.

## Decisions

- **D1, the reason replaces the generic line.** A call window has three rows. The old lines stay for a cause without one (the crew of an anchored boat, who have no loudhailer) and for the jet-ski, which only ever sees swimmers.
- **D2, a number, not a text, is synced.** Every peer reads the line in its own language.
- **D3, what brought them is the first cause.** A soldier always sees the player in the end; the act names what the player did to bring the boat.
- **D4, the cutter's own scenes say nothing of it.** At sea nothing on an island brought it.
- **Solo.** Every test but the one on the synced number plays alone and offline.
