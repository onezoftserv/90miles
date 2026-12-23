# Design: los-rincones

*Los rincones*: the corners, where nobody sweeps.

## Decisions (each with its reason)

- **D1 A bed may belong to an island and not only to a ground.** The river is brackish water, as every pond is. Only the island says that it is a river. `PlaceBed.only_on` names a layout, a chain or a chain's variant, and with no ground at all the bed is the air of the whole island: the secret cay.
- **D2 The surf stays outside a hull.** On the wreck's plates it falls to a third, and on the buoy, where no wave breaks, to 0.4. A share by ground is one line of data.
- **D3 Voices for places are data.** The five places use the voice the bell and the casuarinas have (`cada-cayo-suena`), with a short reach: one hears the chair on the porch, not from the beach. The lighthouse falls by 8 dB with no wind.
- **D4 A thing that comes apart is known by its puff.** The host already tells every peer "a puff here", with the animal's name when it was one. With no name it is a thing. No new message, and the hurricane's own puffs come while its weather blows, which tells which of the two sounds it is.
- **D5 A build is a phrase, not dice.** Two knocks, three strokes of the saw, a knock, three nails, and so on, from the first tick of the work. Two players at one build hear the same job, and it sounds like somebody who knows what comes next. Short holds keep their one sound: forcing a lock is not carpentry. A job shown in pieces, as a client hears of it, or left for less than six seconds goes on where it was.
- **D6 The wound's sound waits 12 seconds, the red glow does not.** The glow is for the eye and says "still". The sound says "look", and it had said so 165 times in one run.
- **D7 The act's name is heard as it is read.** The row waits under the arrival's card, and so does the conch.
- **D8 Taking off is putting on, lower.** One sound less to learn. What the wind or a thief took is not taken off: whoever took it has a sound already.

- **D9 Whether a sound is heard is measured in a whole run.** `mix.py` knows how loud a sound is alone. `tools/audio/run_mix.py` plays what a bot's run asked for as the game would mix it, and says for each sound how far it stands over the rest in the band where it is clearest. Over three runs nothing distorts, and voices and warnings always come through. Two were lost more than others, a third of the steps on a raft's planks and half of the turtle's sighs, so each goes one tier up.
- **D10 An animal that nobody counts still dies as one.** The host left the name out of the message for an animal with no world to count it (a test's), and D4 would hear a thing. It now sends a name no album knows.

## Reference games

- **Brogue CE** (`Combat.c`: what has `MONST_INANIMATE` "is destroyed" and the rest "dies", and unseen "you hear something get destroyed in combat"): borrowed, a thing does not die.
- **Dungeon Crawl Stone Soup** (`branch.cc` `ambient_noise()`: each branch is quiet, normal or loud by its data): borrowed, the air of a place as data on the place. Rejected: that it changes what others hear.
- **Shattered Pixel Dungeon** (`Assets.Sounds.DEWDROP`, `ROCKS`, `DOOR_OPEN`: one short sound for each small thing of the level): borrowed, small things have small sounds of their own.
- **Don't Starve Together** (wiki "Hammer": what is taken down gives back part of what it cost, in a clatter; wiki "Farm Plants": tending is a sound as well as a picture): borrowed, taking down as work and not as a loss.

## Solo

Everything here is heard by one offline player in their own run. Nothing needs a teammate.

## Risks

- **Too much at once.** Beds are the quietest tier, the voices have gaps of 6 to 35 seconds, and all fade within 14 tiles.
- **A trapped animal in a snare is not told.** Only the host knows of it at dawn, and telling would need a new message. Its catch lies there to be seen.

## What the second reading changed (2026-12-22)

- The hat of a kept run was put on again as the run opened: what a body wears in its first two seconds was worn already (`settle_s`).
- The next act's name is told once, also when a note covers the row for a moment.
