# Design

## Decisions
- **Closed eyes are the HUD's question.** `RunHud.screen_covered` already answers it for six watches. The squall's, the norte's and the weather's ask it too and stand still until it is false. Each then says what holds at that moment, so nothing old is told: the squall that fell meanwhile is dropped, the norte is told at the level it has reached.
- **The rumble still sounds.** A sound is heard with the eyes closed.
- **Only the levels of the norte that name clouds wait for the rain.** The last one tells that going out is a gamble and that staying does not help, which holds in any weather. What still waits as the player leaves the island goes unsaid: it is about staying or going.
- **A line that names a way is one that was seen from the water**: it holds `{rumbo}`, or its data says that it names one in its own words (`landing_line_far`, the freighter and the fishing village). Its clock stands still meanwhile, as when the air clears the player sees the place then. They may have walked on by that time, so the way is named from where they stand, and a place they came near to is not told. A hurricane that closes the sea is the exception, for there the line leads to the roof.
- **The warning is chosen as it is shown.** It may wait behind another bubble while the player ties the raft, so what waits is changed there and then, and goes unsaid to somebody who is under a roof as well.
- **Two lines more for each cutter, not a rule more.** In fog the beam does not shine and nobody is spotted, so there is nothing to order: the lines say so and where the engine is heard. If the fog lifts with the cutter there, whoever was told that it sees nothing is called again, as in clear air.
- **The opening's time stands still in the water**, as it does under a talk, and a page that was up for its reading time counts as read.
- **Who needs help is data** (`EncounterTuning.needs_help`), so that a new encounter says it of itself.
- **A mend counts from when its rope is in.** The driftwood lies on every beach, as the goal already has it for a rope in the bag. One that waits for a rope on the bar that has none would hold a player there for good.
- **The sky's own words stay one line each**: the hints and lines that were false in one weather are written to hold in all, and only the insects' first sight, whose advice is the fire, has a second one for the rain.

## Solo
Each watch reads its own peer's screen and player, so the lone player offline has the whole of it. Nothing is sent.

## Reference games
- Don't Starve Together (wiki: "Tent", "Rain"; `docs/REFERENCE_DST.md`): characters comment on what is in front of them now, and a screen that is black says nothing. Borrowed: a comment belongs to a moment in which it can be true.
- Shattered Pixel Dungeon keeps a log of messages that can be read later (`GLog`). Rejected: the row is one line, so what matters is when it goes up.
- Brogue CE stops travel and search with a message on what came into view (`disturbed`, `messageWithColor`), only for what the player can see. Borrowed: what is not seen is not told.
- DCSS orders messages by channel and shows danger first (`mpr`, `MSGCH_DANGER`). Borrowed: news waits behind a danger.
