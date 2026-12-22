## Context

The crossing already has encounters (a castaway, a turtle, a pod): a flotsam beat that is no item, a state of its own in the play state, a line for each outcome. The other raft is one more, with two differences: nobody takes it out of the water, and it depends on what the run did.

## Goals / Non-Goals

**Goals:** the other balseros at sea; what the party did ashore answered there; no other plan moved.
**Non-Goals:** boarding their raft, towing, trading at sea, saving them from a shark.

## Decisions

- **D1. An encounter, not a new system.** Everything it needs (the beat, the take on the host, the play state for clients and joiners) exists.
- **D2. Moods by run flag.** `EncounterMood` holds the numbers and words that stand in while a flag is set; the first in the list wins, so robbed comes before helped. Run flags reach every peer, so each peer reads the same mood with no message.
- **D3. Hailed from the rail.** The prompt sits on the deck's edge on their side while they are in sight. They pass 6 or 7 tiles out, clear of the deck, and stay on the sea after the hail.
- **D4. Numbers.** 15% a crossing (stage 1 on), 8 Ánimo for strangers, 15 and a gift (a tube, a can or a coconut) for the ones helped, −5 when the ones robbed row away. Ignoring them costs nothing: a wave is not a debt, a castaway is.
- **D5. Dice of its own, drawn last.** So every other beat of every plan stays where it was.
- **D6. Drawn from tracked art.** The built raft's frame with the crouched frames of the talker and the run's own mates: the people met ashore are the people met at sea.

## References

- **Shattered Pixel Dungeon, `Ghost.java`** (a quest giver met again changed by what you did): borrowed, the same people answer later. Rejected: a second quest.
- **Brogue CE, `freeCaptive` in `Movement.c`**: borrowed, whoever you freed is on your side when met again. Rejected: they join.
- **DCSS, `attitude-change.cc`**: borrowed, one state for the whole group. Rejected: wrath that attacks.
- **Don't Starve Together, wiki pages "Boat" and "Pirate Raid"**: borrowed, another crew's boat comes alongside yours at sea. Rejected: they raid.

## Risks / Trade-offs

- One more line on the crossing's HUD row: it ranks with the other encounters', after every warning.
