## Context

Conditions already gate greeting variants, and the profile already carries keepsakes, boosts and plants to the host when a player appears. `ConditionData.Kind.RETURNING` and `NpcData.remembers_across_runs` were in the data model and read by nothing.

## Reference games

- Shattered Pixel Dungeon (`Ghost.java` `interact`, `Shopkeeper.java` `chatText`): what a person says depends on the hero's class and depth, and a quest given is not introduced twice. Borrowed: the greeting is picked by who stands there. Rejected: memory that ends with the run.
- DCSS (`_get_speak_string` in `mon-speak.cc`): speech is looked up by prefixes, the most particular first, falling back to the plain line. Borrowed: what happened this run is more particular than an old acquaintance, and the stranger's greeting is the fallback.
- Brogue CE (`saveHighScore` in `platformdependent.c`): the only thing one run leaves for the next is a line in a list. Rejected: too little for a game about people.
- Don't Starve Together (wiki "Crabby Hermit"): she speaks more warmly as she comes to know the player. Borrowed: a second set of lines for someone who keeps coming back. Rejected: a meter for it.

## Decisions

- **D1. Each player's own past.** The count lives in the profile and comes along with the keepsakes; the host keeps it on that player's body. A newcomer in a veteran's party still meets Ramón as a stranger, and gets his introduction. The host decides which lines play and checks a client's claim (known people, a cap), though a false one buys only words.
- **D2. Runs, not talks.** Met is counted once a run, when the run ends, as every count of the profile is.
- **D3. Two steps, at 1 and at 4 runs.** Four is about where the census ran out of new things.
- **D4. This run comes first.** A trip in his boat, his son's photo in hand, the hurricane outside, a colleague: these outrank the old acquaintance, by priority or by file order.
- **D5. A greeting still teaches.** Fefa's bulb, Mirta's trade, Tito's stranger's price and Rosita's hurricane stay in the known face's lines, shorter.
- **D6. Nobody says how the last run ended.** The lines are written so that they are true after a landing, a capture or a death.
- **D7. The libreta skips, it does not shuffle.** The roll by seed and slot still picks where to start; lines already read are passed over. The first run reads as before. The promise keeps its roll: the four slots of a party must differ, and each peer's memory is its own.
