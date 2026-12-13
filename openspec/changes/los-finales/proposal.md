# Proposal: los-finales

## Why

`docs/GAME_DESIGN.md` §13 names five endings. Four are built (`el-estrecho`, `papo`, `la-cuenta`); the fifth, *El Niño*, is never picked ("Yunior does not exist yet"), and el-estrecho's follow-up 5.1 still lists "*Todos* and *El Niño* scenes and the flag-gated epilogue lines". The endings-progression spec already requires the epilogue lines (galleguito, el pilote, almendrón, the sunk car) and no scene carries them. The quests that feed the endings (Ramón's photo, Caridad's lamp, Rodríguez's deal) need two things the ending cannot do today: a line that shows only when a run flag is set, and a slot filled by an NPC who is not a companion (Caridad "is in the credits of every ending" if her lamp was lit). And the run flags those rules read live on the host only (`RunRecord`, "never sent"), while every peer picks its own ending, so a client would show a different card.

This change builds the ending side once, so the quest changes after it only add data.

## What Changes

- **El Niño is picked by data.** A new `NpcData.arrival_ending`: when a companion whose NPC names an ending arrives on land with the party, that ending is picked, after *Devuelto* and before *Solo* (the design's order). The companions thread sets it to `EL_NINO` on Yunior; nothing else in the game names it yet.
- **The El Niño scene.** `ending_el_nino.tres`, a handwritten scene in Yunior's voice ("a different voice reads the credits"): the run's vessel, the count that a kid stops counting, the phone call home, and his credits. It carries the same slots as the other landings (`wave`, `vessel`, `loss`).
- **Lines and roles that read run flags.** A scene line with `conditions` shows only when they hold, and an NPC's `EndingRoleData.conditions` gate its slot lines; both fields exist in the data and nothing reads them. At the run's end the conditions are tested against the run's flags (flag set, quest done, all of, any of, negated).
- **NPCs who are not companions fill slots.** An NPC that never joined fills a role whose state is "any" and whose conditions hold (Caridad's lamp, Ramón's boat), in id order beside the companions.
- **The epilogue lines.** Every landing ending gets the piling line ("Pisamos arena. Ahora empieza la otra cola: la de los papeles."), the galleguito line (`galleguito_a_bordo`) and the almendrón line (`almendron_a_bordo`); *Devuelto* gets the galleguito's own line and the sunk-car line (`almendron_hundido`). They sit before the credits and last words the companions own, so El Chino keeps the last word of *Todos* and Tania's wall stays the last page.
- **Run flags reach every peer.** The host sends each run flag it sets or clears to every client, and the whole set to a joiner or a player back in the run, so every peer picks the same ending and reads the same lines. Exactly 1 player, offline, sends nothing.

## Capabilities

### New Capabilities
- (none)

### Modified Capabilities
- `endings-progression`: MODIFIED "Ending selection" (El Niño picked by an arrived companion's arrival ending), "The ending scene" (five scenes; lines gated by run flags), "Epilogue lines" (where they sit, the Devuelto variants), "Companions in the ending" (role conditions, NPCs that never joined); ADDED "El Niño".
- `coop-networking`: ADDED "Run flags on every peer".

## Impact

- Data: `NpcData.arrival_ending`; new `dialogue/ending_el_nino.tres`; epilogue lines added to the four existing ending scenes.
- Code: `EndingScene` (pick with an arrival ending, conditions on lines and roles, NPCs that never joined, the El Niño id), `RunSummary` (the run's flags), `RunRecord` (a signal on change), `CoopSession` (send a flag, send the set to a joiner), the shell passes nothing new.
- Tests: `test_los_finales.gd` (pick order, conditions, epilogue placement, NPC roles), `test_los_finales_solo.gd` (1 player, offline, through the shell: a landing with the gull flag set shows its line; a fixture companion with `arrival_ending` lands and the card is *El Niño*), `test_los_finales_net.gd` (a flag set on the host reaches a client and a joiner; both pick the same ending).
- Solo: every rule works with one player; nothing needs a teammate.

## Out of scope

- Yunior himself (the companions thread), Caridad, Ramón's photo and Rodríguez's deal (the quest changes after this one fill the slots), the galleguito creature that sets `galleguito_a_bordo` (the final approach), and a drawn scene behind the card.
