# Design: la-marea-avisada

## Decisions

**D1. The time in figures, where the hurricane's is.** Two islands of the run have a clock that ends the stay, one after the other. The storm cay's reads "Ciclón 2:22" beside the hour; the bar's now reads "Marea 5:56" in the same window. The player has learnt to read it one island before. The tide mark's pips stay: they are every island's tide.

**D2. It counts to the last step, not to the next.** The last is the one that acts: the raft leaves. The steps before it only take sand, and their words stay beside the figure.

**D3. The landing line gives the reason and the job.** What the place is, that the tide is rising, and the raft. Not that the raft leaves by itself at the end: that is a mercy, and told as a promise it would be a plan.

**D4. The splash is not held back.** A wave is a noise in the world: it breaks when it breaks, inventory or not. Only the words wait, and two steps under one screen are told as one, the last.

**D5. The figures of a client are its own.** Every peer runs the tide's clock from its landing and is set right at each step, as before; a joiner gets it with the join state.

## Reference games

- **DCSS** (`zot.cc`, `turns_until_zot`; `lm_tmsg.lua`): a floor with a limit shows how much of it is left, and a closing place's messages grow as the end nears. Borrowed: both, the figure and the words. Rejected: showing it only when it is nearly over; six minutes are short enough to show whole.
- **Brogue CE** (`IO.c`, the sidebar's `printProgressBar` for a status running out): what is about to end is a bar that empties. Rejected here: the hurricane's bar is for the storm that blows, the figure for what is coming.
- **Shattered Pixel Dungeon** (`ui/BuffIndicator.java`, `iconFadePercent`): an icon that greys as its time goes. That is what the tide mark's pips were, and nobody read them.
- **Don't Starve Together** (wiki, *Tides*, *Hound*): the character speaks before the danger, not when it has come. Borrowed for the landing line.

## Risks

- A squall's name takes the same window and hides the figure while it lasts, as it does the hurricane's. The steps' lines are still said.
