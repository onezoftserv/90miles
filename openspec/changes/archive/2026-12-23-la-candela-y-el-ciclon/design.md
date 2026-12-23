# Design: la-candela-y-el-ciclon

*La candela y el ciclón*: the fire and the hurricane, the smallest and the biggest sound of an island.

## Decisions (each with its reason)

- **D1 One reader for the island.** `SeaSounds` and `SeaSigns` play a crossing; `IslandSounds` plays the ground this peer's player stands on. It reads what every peer already holds (the lit fires, the sky, the wells, the lightning keeper's own signals) and writes nothing.
- **D2 The fire is a loop, and short of reach.** It is full within two tiles and gone at nine, less than half of any other cue. It is company, so it should be something you walk back to.
- **D3 A fire that wants wood says it.** The prompt to feed it shows only to whoever stands there with wood in the bag. Two tired pops tell everyone near that a minute is left. That is a decision (get up or sleep in the dark), so it earns a sound.
- **D4 Drowned or stamped.** No message says why a fire went out, and none is added for a sound. A fire that goes in a storm, or that was already low, hisses. Any other was put out by a foot.
- **D5 The hurricane is a squall first.** Adding it to the bank's list gives it wind, rain and thunder, silences the birds and brings the storm's tune, with no code. What it has that no squall has is the howl, and the howl starts under the warning's last 45 seconds, before a drop has fallen. Whoever is still tying the raft hears the time run out.
- **D6 It ends.** The wind sags, three drips fall, and a small bird asks whether it is over. The family's four minutes in the closet deserve a punch line.
- **D7 Gusts are the audio's.** Each peer rolls its own, so two friends do not hear the same one. The game's dice are not touched.
- **D8 The mark cuts through.** The crackle before a bolt has its energy above the rain's, from its own side, and stops dead just before the thunder. It works the same at sea, where the mast hums.
- **D9 A place can be small, or need wind.** `PlaceVoice` gains a reach, for what is only heard inside it (the cave), and a calm level, for what the wind plays (the casuarinas).
- **D10 Nightfall is one drum and a frog.** The clock already shows it. The sound is for whoever is looking at the ground, and it is cosy, because the night is when the stories are told.

## Reference games

- **Don't Starve Together** (wiki "Campfire", "Fire Pit"): a fire burns in stages one can see, and rain wears it down. Borrowed: the stage that matters, the last one, is told. Rejected: a different roar for each stage, since ours has two. (wiki "Lightning"): it strikes with no mark. Rejected: ours is a hazard to dodge, so its mark is heard.
- **Dungeon Crawl Stone Soup** (`dat/des/portals/desolation.des`: "You hear a distant wind.", then "The wind is rapidly growing quiet."): borrowed whole as an idea, that a wind's loudness is a clock. (`mon-act.cc`: a prism about to burst "crackles loudly", and "You hear a loud crackle." when it is out of sight): borrowed, the crackle before the bolt.
- **Shattered Pixel Dungeon** (`StormTrap.java`: `Assets.Sounds.LIGHTNING`; `BurningTrap.java`: `Assets.Sounds.BURNING`): borrowed, one sound for a bolt and one for what it burns. Rejected: both in the same instant; the grass is heard once the thunder leaves room.
- **Brogue CE** (`Globals.c`: "crackling flames rise from the blackened item."): rejected as a model here. Its fire is a danger that spreads; ours is a friend that eats wood.

## Solo

A lone player has no one to say "the fire is dying" or "move". Both are now heard. Everything reads the one offline session.

## Risks

- **A long storm is loud.** Rain, wind, howl, thunder and a tune together. The howl was made to sit where the other two have a hole (200 to 700 Hz), and the mix's ceilings hold all of them.
- **Nobody has listened yet.** The sounds were measured and read as spectrograms by two readers. The owner's demo page gets them.
