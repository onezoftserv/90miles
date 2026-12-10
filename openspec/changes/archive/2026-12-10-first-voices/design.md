# Design: first-voices

## Shape

```
IslandTravel (session/Travel, every peer)
└── NpcKeeper "Npcs"           scripts/npc/npc_keeper.gd    RPCs: place, set_quest, hear
      ├── NpcTalk per NPC      scripts/npc/npc_talk.gd      pure: who met him, favour, rotation
      ├── NpcPlacement         scripts/npc/npc_placement.gd pure: rule, POI anchor, cell
      └── NpcTalkPanel (on the HUD)  scenes/npc/npc_talk_panel.gd  local presentation
CoopSession
└── NpcBody "NpcRamon"         scenes/npc/npc.tscn          figure + Interactable (hold 0.5 s)
```

- **Host authority.** The host decides where he stands, who has met him, which lines a talk plays, and the favour. Interactions already run only on the host (`PlayerBody.advance`), so a talk is the host's `Interactable.interacted`; no client request RPC is added and a client can never claim a favour.
- **Every peer sees him** through the keeper's own reliable `place` RPC (id, island index, position, favour state), sent on every island load and to each joiner on `join_state_sent`. Each peer stands the body in the session under the same name; `IslandTravel._clear_level` frees it with the island's furniture. A peer keeps the placement and stands him when its own island of that index loads, so the order of `travel_to` and `place` does not matter (a client that has to ask the host for the island's text loads late).
- **Not the entity spawner.** `CoopSession._spawn_entity` would need a new kind, and three other slices are editing that file now. The keeper's RPC is the same idea (host-owned, joiner-safe) with no shared edit. Moving him onto the spawner later is a small change if NPCs ever move.
- **Position from the POI, not from coordinates.** `NpcPlacement.anchor_of` reads the generated island's `{id, anchor}` records for the rule's `poi_id`; `cell_for` takes the free dry cell nearest it that a player can walk to from the landing. The island-zones change may move POIs: he moves with the traps. No POI: three cells or more from the landing.
- **Talk order** is `NpcTalk.talk(player key, pays)`; the key is the body's instance id, which survives a reconnect's rebind. States are read by name from his `DialogueData`, using the names `QuestData.dialogue_id` already documents (`<quest>_offer`, `_active`, `_done`), plus `greet`, `chat`, `<quest>_met_after`, `<quest>_after`, `prompt` and `<quest>_prompt`.
- **The favour is a `QuestData` in his file**, read by twenty lines of keeper code, not a quest system: step conditions through `ConditionCheck`, `on_complete` and non-item rewards through `EffectApplier`, item rewards through `Inventory.add` with the remainder dropped as a pick-up at his feet (the known "a remainder that does not fit is lost" item in TASKS.md is not repeated here).
- **The panel** copies `ScenePanel`'s card (same constants, portrait frame, 40 chars/s reveal, `CaptureScene.hold_s`) but is paced locally and sits with its bottom at y 298, above the inventory band. `ScenePanel` itself is bound to the capture keeper and its host pacing, so it is not reused as a node.
- **Length cap.** The capture panel shows 7 lines of 392 px, 49 glyphs a line. A talk line is held to 4 lines (`NpcTalkPanel.MAX_LINES`), measured with `ScenePanel.wrap_count` in a test for both languages and the soft variants.
- **The libreta line** is written when the first talk's panel closes (so the two cards do not open at once), through `LibretaKeeper.note` and `Libreta.write_note`. A note carries `note = npc_ramon` and is not the island's own line: `has_entry` skips it.

## Reference games

`reference/` (the three roguelikes' sources) is not cloned in the checkout this was built in, so no file or function there could be read. This section therefore cites only what our own docs already record, says so, and leaves the source check as task 5.3. Nothing below is copied from any game: no code, data, numbers or text.

- **Shattered Pixel Dungeon.** Our docs record nothing about its NPCs. From memory, not verified here: its quest givers stand still on a level, ask for one thing found on that level and pay once. That is the shape of this favour; the file and function names are to be filled in from `reference/` before archive.
- **Brogue CE.** `docs/GAME_DESIGN.md` §11 records "Brogue's freed captives" as the model for companions. Rejected for this change: Ramón does not join the party; companions are a later change. Borrowed from the same idea, as recorded in `openspec/changes/archive/2026-11-14-dropped-teammate-state/design.md` (`IO.c` `printMonsterInfo`): a non-hostile figure is told apart by a word and a look, not by a mechanic. He is told apart by the prompt's words and his own clothing colour.
- **DCSS.** `docs/GAME_DESIGN.md` §17 records "DCSS data files" as the model for content as data. Borrowed: the NPC, his lines, his rule and his favour are files. Nothing about DCSS NPCs is recorded in our docs and none was read.
- **Don't Starve Together** (wiki, own words; `docs/REFERENCE_DST.md` "npcs-dialogue and endings-progression"):
  - *Pearl*, *Crabby Hermit*, *Hermit Island* ("Favours and friendship"): an NPC who cannot be harmed, lives on one remote island, and counts each kind of favour once. Borrowed: one island, cannot be harmed, the favour counts once and changes how he speaks afterwards (his closing line). Rejected for now: friendship tiers, a shop, repeat gifts.
  - *Pig King*, *Pig King/DST* ("A barter NPC in a village"): direct barter resolved on the host, playable by 1 player offline. Borrowed: wood for a lobster and rope, no currency. Rejected: trading hours and the contest.
  - *Pig/DST* ("Followers fed with food"): rejected, as that entry already says: people are not hirelings.
  - *Guide to Don't Starve Lore* (cited by la-travesia): story in fragments, no cutscene. Borrowed: a talk never takes control from the player, and the libreta keeps one line of it.

## Decisions (made without the owner, for review)

1. **Driftwood, 2.** The reef's beach holds 8 and they come back, so the favour never strands a lone player. A raft mend is 1 driftwood and 1 rope, so the favour turns 2 wood into 2 rope and a meal. It is a good trade on purpose: the first voice should be worth walking to.
2. **He takes the wood only after he has asked.** A first talk never takes anything, and the prompt changes to "Darle la madera a Ramón" when the hold will hand it over. There are no dialogue choices yet, so the prompt is the consent.
3. **Island 3 only, always.** `docs/CHARACTERS.md` says "any island, docked at a cove", chance 0.4, with his boat. For a first voice he is certain and in one place; the data rule (min 3, max 3, chance 1) is the edit to change it. The boat is not drawn.
4. **Handwritten, `IMPORTANT`.** CHARACTERS marks him AI; CLAUDE.md says v1 is handwritten only. `dialogue_mode` is HANDWRITTEN and no `ai_profile_path` is set.
5. **Players walk through him.** No collision, so he can never block a path or trap a body on a rock.
6. **A dead or downed player cannot talk; a player who dies mid-talk loses the panel.** The libreta line is still written if they are alive when the panel closes.
7. **His son has no name, and no year is said.** "Hace tres años" and "en el noventa y cuatro" in words; a test keeps the digits out. No line jokes about the missing: the dry lines are about the cooperative, the paperwork and the lobster.
8. **Rotation is per player and starts again each run.** Nothing is stored between runs.
9. **The talk panel does not hide under the capture staging by its own rule**: it closes when the capture scene starts.

## Risks

- Another slice's change to `GeneratedIsland.pois` or `IslandLayout` field names breaks `NpcPlacement`; `test_first_voices.gd` places him on 8 seeds and will say so.
- A fifth look colour: his clothing ramp is not a look slot, so a 4-player party still has four distinct players and him.
