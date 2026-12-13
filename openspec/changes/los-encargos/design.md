# Design: los-encargos

## Context

See proposal.md (Why). What exists and shapes the approach:

- **Favours are paid only to standing NPCs.** `NpcKeeper._on_talked` asks the roles' `talk` first, then `NpcTalk.talk`, and on a paid favour runs `_pay` (steps' `on_complete`, rewards), sends `set_quest`/`set_favour` to every peer and calls every role's `favour_done`. A joined companion has no standing body: its hold lands in `CompanionKeeper.used(body, by)`, which runs its own chain (insist, talked back, cure, dose, flask, food, need lines, chat), and its prompt comes from `CompanionKeeper.prompt_for`. Neither looks at favours.
- **`NpcTalk.payable(actor)`** already returns the first open favour whose steps' conditions all hold for the actor (la-foto), `prompt_text(locale, true, favour)` reads `<quest>_prompt`, and `state_lines` plays any state with its conditioned variants (highest priority whose conditions hold for the actor).
- **No condition reads the hand.** `HAS_ITEM` counts the whole inventory. The held item is `ToolVerbs.held_item(by)` (the selected slot); the feeding and flask hand-overs already read it.
- **Found pages** (`FoundPages.lay`, host, at each island load) lay a table row's item beside a point of interest on the first islands from `from_island` that have it, remembering the islands per item (`_laid_on`), again on a reload. `NpcKeeper` attaches before `FoundPages` in the shell, so the companion keeper's `island_ready` (landing, leaving behind, lost at sea, each clearing `companion_<id>_alive`) has run when pages are laid.
- **Endings** fill a slot from NPC roles in NPC id order (`EndingScene.slot_lines`), each role tested against the run's flags (`EndingScene.holds_one`: FLAG_SET, QUEST_DONE, ALL_OF, ANY_OF, negate). Yunior already has `Role_chair` (Los que llegamos, lost) and `Role_last_wall` (Solo, lost). The scene files belong to the endings work; this change adds only Yunior's own roles and lines.
- **The last island** is `IslandTravel.on_last_island()`. Tomás already asks to stay there from `CompanionKeeper._arrived`, which runs when a companion joins or lands.
- `las-nasas` (open PR) rewrites `NpcTalk.talk` (favours asked in turn) and touches `_on_talked`; the companion path here never calls `NpcTalk.talk`, and its favours have no `_active` lines, so they are never asked in turn.

## Goals / Non-Goals

**Goals:**
- One pay path for favours, whoever is paid: a standing NPC or a joined companion.
- The truth or the lie chosen with what the player holds, as every hand-over in the game.
- No generator change, no new autoload, no scene file of another change edited.

**Non-Goals:**
- A choice panel, a quest log, a drawn body for the uncle (proposal, Out of scope).
- Favours on any other companion: the path is general, but only Yunior has favours now.

## Decisions

### D1. A joined companion's favours are paid from `CompanionKeeper.used`, through `NpcKeeper.settle_favour`

`used` computes `npc_talk.payable(by)`; when it is not null (and no earlier hand-over applies) the host marks it done on its own `NpcTalk`, calls `keeper.settle_favour(npc_talk, favour, by, body.global_position)` and plays `<quest>_done`. `settle_favour` is the block lifted out of `_on_talked` (`_pay`, the `set_quest`/`set_favour` RPC, the roles' `favour_done`), which `_on_talked` now calls too: one path for both.

- *Alternative: send a joined companion's hold through `_on_talked`.* Rejected: `_on_talked` needs the standing body (`body_of(id)`, gone once joined) and would skip the companion's own chain (its flask, food, cures).
- *Alternative: copy `_pay` into the companion keeper.* Rejected: two pay paths drift (las-nasas already added route grants to `_pay`).

### D2. Where a favour sits in the companion's chain

In `used`: insist, talked back, cure, dose, pour into a flask that has room, food, **favour**, flask full, resting, afraid, hungry, flask empty, no doses, chat. In `prompt_for`: cure, dose, flask with room, food, **favour** (`prompt_text(locale, true, favour)`), talk. What the player holds to eat, drink or cure always means that hand-over (they chose to hold it); the favour comes before the "flask full" and need lines because `prompt_for` already shows the favour's prompt for a full flask (`_fill_in_hand` is 0 then), and the hold must do what the prompt said.

### D3. `ITEM_IN_HAND`, a condition kind

Appended after `BINOCULARS_SEE` (saved kinds keep their numbers). `ConditionCheck` reads `ToolVerbs.held_slot(actor)`: the slot holds `ref_id`, at least `amount` (1 when 0). On the host it reads the host's copy of the player (its selected slot comes with the player's intents); each peer's prompt reads its own player. `EndingScene.holds_one` does not read it (an ending has no hand) and warns once, as for any other kind.

- *Alternative: a "held" flag on `QuestStepData`.* Rejected: conditions are the data vocabulary; a kind serves any later hand-over (a trader asking for the item held out, a sign shown).

### D4. The truth and the lie are two favours, ordered

`yunior.tres` quests, in order:

| Favour | Step conditions | `on_complete` |
| --- | --- | --- |
| `yunior_el_telefono` | HAS_ITEM `cargador_solar` | TAKE_ITEM `cargador_solar` |
| `yunior_tio` | ITEM_IN_HAND `reloj_del_tio` | TAKE_ITEM `reloj_del_tio`, METER_ADD MORALE −15 |
| `yunior_tio_callado` | HAS_ITEM `reloj_del_tio`, NOT ITEM_IN_HAND `reloj_del_tio`, NOT FLAG_SET `yunior_tio_done` | none |

`payable` takes the first open favour that holds, so the watch held out is the truth and the watch carried is the lie; the charger, first, is handed over before either when both are carried. After the lie the truth stays open (the watch is kept). After the truth the lie's NOT FLAG closes it for good, even if a reloaded island laid a second watch. Each sets its own `<quest id>_done` flag through the shared pay. While the watch is carried, his plain talk *is* the lie, and the prompt says so ("Decirle a Yunior que no lo has visto"), so it is never by accident; a player who has not decided keeps the watch out of the bag (drops it) or holds it out.

- *Alternative: a dialogue choice on the talk panel.* Rejected: NPC talks are line sequences with no choices, and every hand-over (Ramón's wood, trades, feeding) is "what you hold out".
- *Alternative: lying by holding something else out.* Rejected: it hides the choice behind an arbitrary item.

### D5. The cost of the truth

−15 morale to the teller alone (EffectApplier applies METER_ADD to the subject, the paying player). It sits between Yunior's shark scare (−10 to everyone) and leaving him behind (−20 to everyone): saying it hurts more than a scare, less than abandoning him, and it is the teller's to carry. The lie costs nothing now; it shows in his chat and in *El Niño*. The watch kept by the lie is worth 4 in trade: the lie can be turned into water, which is the temptation; the charger is worth 3.

### D6. The items are found pages that wait for his flag

New `FoundPage.while_flag`; `FoundPages.lay` skips a row whose flag the host's run record does not have (before `due`, so an island without the flag does not count and a reload lays it again only while the flag holds). Rows: `cargador_solar` beside `flotsam_line` from island 3 and `reloj_del_tio` beside `balsa_vacia` from island 4, one island each, `scaled_by_finds` false, `while_flag = companion_yunior_alive`. He joins on islands 2 to 5, so the first island that can lay either has loaded after he joined; the flotsam line is the wreckage the design names ("wreck loot"), and from island 4 the watch is on a later island than the charger whenever he joins on the coast cay. Every reef guarantees both points today. When the shipwreck reef's El ahogado lands (islands work), a row beside its point can lay the watch there instead; nothing here needs to change for that.

- *Alternative: a point of interest per item in the generator.* Rejected: it changes islands' shapes and loot (bands move) and is the islands work's area.
- *Alternative: lay the items when he joins, on that island.* Rejected: the design puts the uncle on a later island, and the island he joins on loaded before he joined.

### D7. The call on the last island

`CompanionData.last_island_call` (a state of its dialogue) and `last_island_call_flag` (a run flag, or empty). `CompanionKeeper` checks it in `_arrived` (as it lands or joins) and in `favour_done` (the NpcRole hook, after the shared pay): on the last island, alive, ashore, flag set, not yet called (`Member.last_called`, kept for the run, so a reload does not repeat it). It is a call-out (`_call`: every peer shows the bubble over the companion), so it fits 120 characters. Yunior's `phone_call` is a missed call home ("un timbrazo"): with no credit he cannot talk, but one ring tells his mother he is alive. That keeps the endings consistent: in *El Niño* his phone finds signal and her message, and he still asks for a phone at the first house with a light (the scene's own line); in *Devuelto* she calls him.

### D8. The endings read his errands through his own roles

New roles on `yunior.tres`, in this order (it orders the lines inside a slot): *El Niño* `beach` (ARRIVED) with FLAG `yunior_el_telefono_done` → `ending_beach_phone`; FLAG `yunior_tio_done` → `ending_beach_watch`; FLAG `yunior_tio_callado_done` and NOT FLAG `yunior_tio_done` → `ending_beach_cap`. *Devuelto* `deck` (ANY) with FLAG `companion_yunior_alive` and FLAG `yunior_el_telefono_done` → `ending_deck_call` (as Ramón's deck role). *Los que llegamos* `empty_chair` (LOST) with FLAG `yunior_el_telefono_done` → `ending_chair_charged`; the existing `Role_chair` gains NOT FLAG `yunior_el_telefono_done`. No scene file changes.

### D9. Lines and chat variants

His chat gets conditioned variants (state variants with priority): after the charger (priority 1), the phone line says it charges now; after the truth (priority 2), two lines about the watch replace the phone line; after the lie and never told (priority 2), he waits for his uncle on the beach. The base chat gains one line asking for his uncle (the quest's ask; his greeting already asks). Prompts and done lines as in the specs. Every bubble line (the call, chat, states) fits 120 characters; football stays "el diez"; soft variants where he swears.

### Reference games

- **Shattered Pixel Dungeon.** `Wandmaker.interact` (actors/mobs/npcs/Wandmaker.java) checks the hero's belongings for the quest item: with it, the hand-over; without it, a reminder line. Borrowed: talk while carrying is the hand-over, talk without is the plain line (D1, D2). `Wandmaker.Quest.spawnRoom` makes the quest's item room only for a run where the quest is in play: borrowed for the waiting page (D6). Rejected: `WndWandmaker`'s reward window that pauses the game; our co-op is real-time and the reward here is the story, not a pick.
- **Brogue CE.** `keyInPackFor` and `keyMatchesLocation` (Items.c): a key works when carried to its place, from anywhere in the pack. Borrowed for the charger (HAS_ITEM, carried anywhere). Our new idea on top is the hand: the same item carried or held out means two different things (D3, D4).
- **DCSS.** No NPC quests; `join_religion` (religion.cc) makes a commitment the game remembers and holds you to. Borrowed: the truth is one-way (D4, the lie closes once told).
- **Don't Starve Together** (wiki, ideas only). "Hermit Crab": an NPC with small tasks whose lines change as they are done; borrowed for his chat variants (D9). "Pig King": items handed to an NPC directly in the world, no menu; borrowed for the hand-over (D4). Rejected: the Hermit Crab's friendship levels and rewards ladder; Yunior pays nothing, his errands pay in the ending.

## Numbers

| What | Value | Why |
| --- | --- | --- |
| Truth's cost | −15 morale, the teller only | D5 |
| Charger | from island 3, beside the flotsam line, 1 island | D6 |
| Watch | from island 4, beside an empty raft, 1 island | D6 |
| Trade value | charger 3, watch 4 | D5 |
| The call | once a run, last island, ≤ 120 characters | D7 |

## Risks / Trade-offs

- [The lie replaces his plain talk while the watch is carried] → The prompt names it; holding food, drink or a cure still does that hand-over; dropping the watch restores the chat.
- [Both items land on the same reef when he joins on island 3] → Acceptable; the watch still comes after he asks, and the reef already holds several finds by its empty raft.
- [No island with the point after he joins (the islands work may change islands 3 to 6)] → The item never appears and his errand stays open, as Ramón's photo can; the shipwreck reef can add a row (D6).
- [las-nasas merges first] → `_on_talked`'s paid block moves into `settle_favour`; the rebase keeps its asked-favour lines after the call. The companion path never calls `NpcTalk.talk`.
- [A client's selected slot races the hold] → The host decides from its own copy (as feeding does); a mismatch at worst shows the other prompt for one frame and the host does what its copy says.
