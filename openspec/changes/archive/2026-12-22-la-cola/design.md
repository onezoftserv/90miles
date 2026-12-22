## Context

`SetPieceSite` stands a set piece with choices on a drawn island, and does what a choice says the moment it is picked. The village (`coast_cay_caserio`) has a rusted well with an endless brackish drink, and a camp of other balseros whenever it stands.

## Goals / Non-Goals

**Goals:** three ways to the same water, paid in time, in health or by being the right person; a wait that is not a loading bar.
**Non-Goals:** a playable queue with places; NPCs to talk to one by one; fighting people.

## Decisions

- **D1. On the set-piece panel.** Choices, needs, refusals, co-op and joiners are built and tested there. The queue is data and a look.
- **D2. A wait is a due time on the run's clock.** Not a hold and not a skipped clock: the player spends it as they like, and sleep or a siesta makes it pass sooner, as it does everything else. One number is sent and every peer counts it down itself. It is a field of the choice (`after_s`), so the wedding uses it too.
- **D3. The turn is kept.** Due with nobody there, everybody is told and it waits. Missing a turn by ten seconds after 150 would be a punishment for playing.
- **D4. Patience may run out.** The other choices stay open during the wait; taking one calls it off.
- **D5. The well is shut meanwhile.** Its drink is worth little (5 net), but a well you drink from past the queue makes the queue scenery. The lagoon and the coconuts stay.
- **D6. What it pays.** Two lighthouse-well cups (30 Sed each), three for the Maestro. "Fight" is 15 Salud, once, and never on a player below 25: these are people, not creatures.
- **D7. Solo.** Waiting and cutting in need nobody; the Maestro's way is a bonus for that background.
- **D8. Two villages in five,** once a run, on its own dice, beside whatever else the village stands.

## References

- **Shattered Pixel Dungeon, `Blacksmith.java`, `Wandmaker.java`**: borrowed, one of several rewards or ways and the rest are gone. Rejected: a window that closes the matter at once.
- **Brogue CE, `Time.c` (`autoRest`)**: borrowed, time as the price, passed faster by resting. Rejected: searching while you wait.
- **DCSS, `delay.cc`**: borrowed, a job with a length that something else can call off. Rejected: standing still for it.
- **Don't Starve Together, wiki page "Crock Pot"**: borrowed, start it, go about your day, and it waits for you when it is done.

## Risks / Trade-offs

- A party can start the wait and leave on the raft: the turn is lost with the island, as it should be.
