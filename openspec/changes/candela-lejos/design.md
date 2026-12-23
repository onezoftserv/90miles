## Reference games

- **Shattered Pixel Dungeon** (`items/bombs/Noisemaker.java`, `NoisemakerFuse.act`, `mob.beckon`): a noise set down somewhere else calls the mobs there, and the hero uses the empty rooms they leave. Borrowed: the lure works by place, and the player walks away from it.
- **Brogue CE** (`Items.c`, `aggravateMonsters`): an alarm brings everybody to its spot, the player's side of the map included. Borrowed: the lure has a price, the hunters are now here.
- **DCSS** (`shout.cc`, `noisy`): a noise has a place and a loudness, and monsters that hear it go to look. Already how our noises work; nothing new taken.
- **Don't Starve Together**: no guards to fool. Nothing borrowed.

## Decisions

- **One rule, the signal fire's.** "The guard busy at someone else's fire" already says a squad ashore for smoke watches the point and not the sea, more than 12 tiles off. A player who saw it once and tried it with their own fire was told no for a reason nobody could guess.
- **Being spotted ends it.** Someone else's fire has no owner to find. Yours does: a soldier's, a light's or another boat's sighting tells the guard there is somebody leaving, so they look at the sea again. That is the risk to manage, with three soldiers ashore for three minutes.
- **It is not free.** A fire's wood and a light, near the shore, away from the raft and in the boat's sight; the squad searches every lit fire, the camp's by the raft included; and by then the raft must be ready.
- **Smoke and noise only.** A spot, a seen launch, the crew's alarm: they know somebody is there. A sweep is a routine search. A flare already blinds the boat in its own way (bengala) and is left as it is.
- **The Músico gets something alone.** Of the six oficios theirs was the one with nothing for a solo run (18 of 40 landed by the test bot, 23 for the Pescador on the same seas). The maracas carry 12 tiles, eight plays a pair: a lure that needs no wood and no light.
- **State.** The boat carries the cell its squad came for (`called_to`), synced beside its landing cell and part of what a joiner gets; every peer judges by it, so the host's answer and each prompt agree. No new message. A kept run keeps no boat, so nothing to save.
- **The numbers are Duet's.** The distance is data on the patrol boat; 0 turns it off.
- **Solo.** One player lights the fire, walks back and launches alone. Nothing needs a teammate; with two, one can stay by the fire and be the one who runs.
