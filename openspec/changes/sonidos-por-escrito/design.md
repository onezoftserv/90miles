# Design: sonidos-por-escrito

## Reference games

- **DCSS** (`shout.cc`: `monster_shout`, `item_noise`; `beam.cc`; the `MSGCH_SOUND` channel): a noise the player does not see is a line of its own kind, "You hear a grinding noise". Borrowed: the line names the noise, not who made it. Rejected: a line in a log. Ours is real time, so a sound shows for a moment beside the play.
- **Brogue CE** (`Combat.c`: "you hear combat in the distance"): the same for a fight out of sight. Borrowed: only what can be heard from here is written.
- **Shattered Pixel Dungeon** (`actors.properties`: `actors.mobs.mob.died`): one line for a death out of sight, no direction. Added: the side, which our sounds have and theirs do not.
- **Don't Starve Together**: hounds are told by growls that grow louder and by what the character says ([Hound/DST](https://dontstarve.wiki.gg/wiki/Hound/DST)). Our people already say the big ones; this covers the rest.

## Decisions

**D1. It listens to AudioManager.** Every sound goes through that one place, already placed and already dropped when it is too far. A new sound is written with no code, and nothing is told that a hearing player would not get. The volume does not matter, so it works with the sound at 0.

**D2. The words are data beside the sound.** `SoundData.caption_es` and `caption_en`. Several creatures share a sound (the land crab, the ants and the scorpion all click), so the words name the sound: "Chasquido".

**D3. Not everything.** A step, a blow or a menu's tick would bury the bark. The test's list says which sounds have no words and why the screen already tells them. A new sound must go on one side or the other.

**D4. Warnings stay, places do not.** A patrol's motor stays up while it is heard, since its going quiet is news too. A generator beside the camp is written when it starts to be heard and not again until it has been quiet. Warnings leave at least one row for what is heard once.

**D5. The lower left corner.** Left of the strip at its twelve slots and under the notice row, nothing else is drawn. Three rows, or two at "Grande". The interact prompt keeps clear of it as of any HUD window.

**D6. Off at first.** Most players hear it, and the corner is quieter without it.
