# Design: los-finales

## Context

See proposal.md for why. Today `EndingScene` (el-estrecho, papo, la-cuenta) is pure: `pick(landed, devuelto, survivors, met, lost, dead)` and `pages(ending, catalog, locale, fates, vessel, dead)`, called once per peer by `EndingScene.fill` from the shell's run end. Slot lines become companion lines through `NpcData.ending_roles`, read only for companions in `RunSummary.companion_fates`. Two data fields are declared and never read: `DialogueLineData.conditions` ("the line plays only when all hold") and `EndingRoleData.conditions` ("Caridad: if you lit the lamp"). `ConditionCheck` tests a condition against a player body, which a run's end does not always have (the card shows on a dead player's peer too, for Devuelto). Run flags live in `CoopSession.run_record`, host only ("never sent"), while each peer fills its own summary.

## Goals / Non-Goals

**Goals:**
- Every ending decision and line reads data the quest changes can add without a script edit: an NPC's arrival ending, a line's conditions, a role's conditions.
- Every peer shows the same card, solo included.

**Non-Goals:**
- No new condition kinds and no choices on the card.
- No change to how companions' fates are settled, or to the Devuelto router.

## Decisions

### D1. The pick reads an arrival ending from the NPC

`NpcData.arrival_ending: int` (a `DataEnums.Ending`, -1 for none, shown in the inspector with `@export_enum`). `EndingScene.fill` looks through the companions whose fate is ARRIVED (in id order) and takes the first that names an ending; `pick` gains an `arrival` argument tested right after `devuelto`. Only El Niño is meant for it, so it is tested before Solo, as the design's order puts `el_nino`.

Alternatives: a run flag `yunior_alive` set by a Yunior hook (the npcs-dialogue "Ending flags" list names it). Rejected for the pick: a flag set when he lands still has to know he landed with a living rider, which `CompanionKeeper.fates()` already settles; reading the fate keeps one source of truth. The companions thread may still set the flag for other lines.

### D2. Conditions at the run's end are read from the run's flags

`EndingScene.holds(conditions, flags)` reads FLAG_SET (the flag), QUEST_DONE (the flag `<quest id>_done`, which `NpcTalk.done_flag` sets), ALL_OF and ANY_OF (their children), and `negate`. Any other kind is false, with one warning per kind, as `ConditionCheck` treats kinds it does not build. `RunSummary.flags` copies the run record's flags when the summary is collected, so `pages` stays pure and tests can pass flags by hand.

Alternative: run `ConditionCheck` with the first living player as the actor. Rejected: a Devuelto card has no actor on land, a dead player's peer has none alive, and item or meter conditions would make the card depend on whose peer shows it.

### D3. Who fills a slot

For every NPC in the catalog, in id order: a met companion fills a role for its fate when the role's conditions hold (no conditions: holds); an NPC that never joined fills a role only when the role's end state is ANY and it names conditions that hold. The second rule keeps today's data unchanged (no role is ANY today) and stops a role with no gate from crediting someone nobody met.

### D4. Lines gated by flags, and where the epilogue sits

A scene line (or a line of a state it pulls in) with conditions shows only when they hold. The epilogue lines are such lines in each scene's `scene` state, so each scene orders them itself: right after "Nadie se quedó atrás. Ni uno." and before Yusnavy's `inning`, El Chino's `credits` and Marisol's `baby` in *Todos* (his ninth inning is the end of a card nobody narrates after), before Tania's `last_wall` in *Los que llegamos* and *Solo*, before Yunior's last words in *El Niño*, and before "La próxima vez." in *Devuelto*. Every scene also gets a `credits` slot after its epilogue and before the page a companion owns at its end (Todos already had one), so someone remembered in the credits of every ending (Caridad's lamp, PR 3) needs only an NPC file; an empty slot is no page. Texts: the piling line is the design's ("Pisamos arena. Ahora empieza la otra cola: la de los papeles."); the galleguito, almendrón and sunk-car lines are ours, in the spoken register the narrator uses. In *Devuelto* the almendrón line needs `almendron_a_bordo` and not `almendron_hundido`, and the sunk-car line replaces it.

### D5. Run flags are mirrored, not decided twice

`RunRecord` emits `flag_changed(id, set)` from `set_flag`/`clear_flag` (only when the value changes). The session, on the host, sends each change to every client (`receive_run_flag`, reliable, call_remote) and sends the whole set to a joiner or a rejoined player right after its kills (`receive_run_flags`). A client keeps them in its own run record; the host never reads a client's. Bounds: at most 256 flags in a set, ids of 1 to 64 characters, anything else dropped. Solo: an offline peer has no remote peers, so nothing is sent.

Alternative: the host sends the finished ending to clients. Rejected: a client fills its summary the frame its own `travel.check()` says the run is over, which can come before any host message; flags already on the client cost nothing at that moment, and FLAG_SET conditions on clients (prompts, talk variants) become right too.

### D6. The El Niño scene

`ending_el_nino.tres` (kind ENDING, ending 4), lines spoken by `yunior` and the narrator: the title "El Niño.", the `wave` slot (Tomás waves in every ending), the `vessel` slot with one line per vessel and a fallback, Yunior's arrival, the `loss` slot (a count he stops before the end), the phone call home ("Mami, soy yo"), his offside joke about the sharks, the epilogue lines, the `credits` slot, and his own credits as the last word. No `empty_chair` slot: there is no pier in it. CHARACTERS.md has him talk about a real footballer; CLAUDE.md allows no real people in dialogue (repo review item 56), so his football is generic: the sharks were offside the whole trip.

## Reference games

- **Shattered Pixel Dungeon** `scenes/SurfaceScene.java`, `create()`: the win scene draws the hero and, beside them, the ally the hero brought (a ghost from the dried rose, an earth guardian from the wand), chosen from what came along. Borrowed: the ending shows who came along, through slots filled by who arrived; and one arrival (Yunior) is enough to change which scene plays. Rejected: `AmuletScene`'s last choice to stay or leave; our landing is the end, with no question on the card.
- **Brogue CE** `src/brogue/RogueMain.c`, `victory(boolean superVictory)`: two win texts, the greater one picked by what the player carries out (every lumenstone). Borrowed: an ending picked by one check in a fixed order, the rarer one first (El Niño before Solo and Todos). Rejected: the treasure tally on the win screen; the run summary already counts the run.
- **DCSS** `crawl-ref/source/hiscores.cc`, `scorefile_entry::death_description`: `KILLED_BY_WINNING` and `KILLED_BY_LEAVING` share one ending whose words change with what was carried out (runes, gems, the Orb). Borrowed: epilogue lines as words gated by flags inside a scene, not new endings. Rejected: points per item carried.
- **Don't Starve Together**: no ending at all; the closest payoff is the hermit's last favour, which hands over a keepsake ([Pearl](https://dontstarve.wiki.gg/wiki/Pearl), [Hermit Island](https://dontstarve.wiki.gg/wiki/Hermit_Island)). Borrowed: an NPC's finished favours show at the end (Caridad credited when her lamp was lit), as data on the NPC. Rejected: an ending-free sandbox; a run is a journey with an arrival.

## Risks / Trade-offs

- [The unconditional piling line adds a page to every landing card, so tests that read a card by page index or by its last page move] → Re-pin with a dated comment; the spec keeps El Chino's and Tania's last pages, which the placement in D4 protects.
- [A flag cleared on the host after a client filled its summary] → The summary is filled once the run is over; no flag changes after that.
- [A forged flag message] → Only the host's messages are read (`multiplayer.get_remote_sender_id() == HOST_ID`), with size bounds.
- [NPC ids in id order change slot order when an NPC is added] → The order is stable for a given catalog and the same on every peer; scene authors order slots, not NPCs.
