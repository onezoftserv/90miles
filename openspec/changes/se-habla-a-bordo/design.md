## Context

`a-bordo` draws the companions on a crossing and `se-corrio-la-bola` gave them a way to speak without being asked, but only ashore: its keeper looks for a companion's body near a player, and at sea there is none. The call windows also close when a player leaves the island, because every speaker used to be on it.

## Decisions

- **D1. A keeper of its own.** Ashore the question is who stands near whom; at sea it is what the crossing just did. `SeaTalkKeeper` reads the crossing's plan and its vessel on the host and changes nothing in either. `NewsKeeper` stays as it is.
- **D2. Nine moments, named in the data.** Setting off, calm, shark, hit, squall, land, Florida, a rider overboard, the vessel broken. A line's `slot` names its moment and the state is `mar`, as the news does with `noticias`; a new companion needs no script.
- **D3. What happened goes before small talk.** A shark, a rock, a wave or a squall is worth a word for twelve seconds after it; then land in sight; then setting off, in the first fourteen seconds; then the calm, at most twice.
- **D4. Danger has the player's eyes first.** Nobody speaks while the crossing's HUD calls a danger or a cutter bears down (`CrossingHud.danger_called`, what the libreta's pages already wait for), nor small talk while a rider is in the water. A line under way is not cut short: it lasts four or five seconds and covers nothing.
- **D5. Few.** Eleven seconds between two lines, five in a crossing, three from the same companion. With one companion that is three lines in some seventy seconds, and a run of six crossings spends his twenty.
- **D6. The window goes under the vessel, out to one side.** Rocks, debris and flotsam come from the north and fins from the sides; south of the deck there is only wake. Tried above the speaker, as ashore, the window sat on the lane the player was reading; tried centred under the deck, it landed on the prompt. The seat at the west end talks to the west and the one at the east end to the east, which also tells who is talking.
- **D7. Overboard, one shout.** When a rider falls in, or when the vessel breaks, one companion says one line a second later, danger or not: silence would be stranger there than a joke. It is a shout to climb back up or to keep swimming, and never a promise of help, because a companion gives none. Each comes once a crossing. Nobody has died then; if a rider dies, nobody speaks again on that crossing.
- **D8. Not on swimmers' routes or boards.** Whoever swims the whole way saves their breath, and there the companions swim beside the riders, with no seat to talk from.
- **D9. Heard is heard.** The lines count for the profile as any other (`nadie-empieza-de-cero`), so the next run starts at the ones not heard. What was said this run comes back with a saved run.

## Reference games

- Don't Starve Together (wiki "Quotes" pages, as noted in `meter-voices`): a character says a line over their head when something happens to them, the sea included. Borrowed: the short line at the moment itself. Rejected: that only the player's own character speaks; here it is whoever rides with you.
- DCSS (`dat/database/monspeak.txt`, noted in `el-galleguito`): speech kept as data by speaker and situation. Borrowed. Rejected: the chance each turn; a crossing is short, and a line that comes at random comes at the wrong time.
- Brogue CE: allies travel with the hero and say nothing. Rejected.
- Shattered Pixel Dungeon: nobody rides with the hero. Nothing to borrow.

No code or text was taken from any of them.

## Risks

- A line can be on show when a danger is called a second later. It is under the deck and the danger row is at the top, in its own place; the next line waits.
- The host reads the danger row of its own screen. On a crossing the host does not ride, the row still works from the same plan, except for what depends on the viewer (tied down or not).
