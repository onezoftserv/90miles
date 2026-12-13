# Proposal: la-foto

## Why

`docs/CHARACTERS.md` gives Ramón three quests and an ending change; of them only a first voice (`first-voices`), the sandbar boat (`la-esperanza`) and his cove (`la-caleta`) are built. *La foto* is the one the endings need: "find his son's raft (a wreck on a later island) and bring back the photo nailed inside. Reward: the *Nudo del pescador* keepsake unlock and the fuel he was saving", and "if you bring him the photo, he comes with you on the final crossing and appears in *Todos*. If you took his boat without him, *Los que llegamos* mentions him." `los-finales` built the ending side (lines and roles that read run flags, NPCs who never joined, run flags on every peer). Nothing yet lets an NPC ask for a second favour, join the party because of one, stand on the journey's last island, or open a keepsake; the data model already names the last two (`EffectData.Kind.JOIN_PARTY`, `UNLOCK_KEEPSAKE`) and nothing reads them.

## What Changes

- **The photo.** A new item `foto_del_hijo` (a hand-drawn icon), laid once a run as a found page beside the son's raft on the first island from 4 on that has one: the new `balsa_del_hijo` POI (the islands thread places it on the shipwreck reef) or, today, the reefs' empty raft (`balsa_vacia`). A found page gains `from_island` and `scaled_by_finds` (Tania does not double a one-off object), and one item is laid at most once per island load.
- **Ramón on the last island.** A spawn rule may name the journey's last island (`NpcSpawnRuleData.last_island`); Ramón stands there, beside the landing, on any chain, from island 3 on. He now stands on up to three islands of a run.
- **Later favours.** An NPC's quests after the first are favours it takes by hand: a player who has met it and holds what one asks for sees its prompt ("Darle la foto a Ramón"), and the hold pays it (its own `_done` lines, its rewards, its done flag). Met for the first time with that thing in hand, the NPC asks for it instead of offering its first favour. The first favour keeps every rule it has. Every peer and a joiner learn which favours are done.
- **Joining by a favour.** A favour may pay `JOIN_PARTY`: the NPC it names joins the party from its spot once the talk is said, as a companion that joined by talking does. An NPC whose own favour makes it join never joins on a talk, and stands by its own rules, outside the companion lot and its budget of three. Ramón gets a companion block (a flask, one seat) and *La foto* pays the bidón ("the fuel he was saving"), the flag `ramon_photo` and his joining.
- **Keepsakes from a favour.** `UNLOCK_KEEPSAKE` sets the run flag `keepsake_<id>`; at the run's end every peer opens the keepsakes its run's flags name, for good. *La foto* opens the *Nudo del pescador*, which still opens after three raft crossings.
- **Ramón in the endings.** Data roles: *Todos* and *El Niño* (a new `beach` slot) when he arrives, *Los que llegamos* at the pier when he arrives and at the empty chair when he died or was left behind, *Devuelto* when the coast guard takes him with the party (a new `deck` slot: "Otra vez tú, viejo."), and the *Los que llegamos* mention when the party rode his boat and he never came along.

## Capabilities

### New Capabilities
- (none)

### Modified Capabilities
- `npcs-dialogue`: ADDED "Later favours", "Joining by a favour", "Ramón on the last island", "La foto".
- `crafting-inventory`: ADDED "A found page from a later island".
- `endings-progression`: ADDED "Keepsakes opened by a favour", "Ramón in the endings".

## Impact

- Data: `NpcSpawnRuleData.last_island`, `FoundPage.from_island` and `scaled_by_finds`; new `items/foto_del_hijo.tres` (and its icon), `pois/balsa_del_hijo.tres`; `found_pages.tres` (two photo rows), `npcs/ramon.tres` (last-island rule, *La foto*, companion block, ending roles), `dialogue/ramon_talk.tres` (photo greeting and ask, hand-over, companion lines, ending lines), `dialogue/ending_el_nino.tres` (`beach` slot), `dialogue/ending_devuelto.tres` (`deck` slot), `items/nudo_pescador.tres` (hint).
- Code: `NpcPlacement.rule_for` (last island), `NpcTalk` (favours by list), `NpcKeeper` (pay the favour held, JOIN_PARTY, tell every peer and a joiner), `CompanionKeeper` (no join on talk for such an NPC, a deferred join, chat variants for the talking player), `CompanionLot` and the NPC keeper's budget (leave such a companion out), `TradeKeeper` (no panel for an NPC who left his spot), `FoundPages`, `EffectApplier` (UNLOCK_KEEPSAKE), `Recuerdos` and `RecuerdosKeeper` (open from the run's flags).
- Tests: `test_la_foto.gd` (pure: favours by list, prompts, the page rows, the last-island rule, the lot, keepsakes from flags, Ramón's ending lines), `test_la_foto_solo.gd` (one offline player through the shell: photo on island 4, Ramón on the last island, hand-over, he joins, crosses and lands, *Todos* with his line, the knot opens), `test_la_foto_net.gd` (a client hands over the photo; every peer knows; both cards match; the client's profile opens the knot).
- Solo: every rule works with one player; nothing needs a teammate.

## Out of scope

- *Las nasas* (pulling four traps and the ride) and anything he remembers between runs; *El trato* is la-caleta's. Caridad, Rodríguez and the drawn ending scenes are later changes. The shipwreck reef that places `balsa_del_hijo` is the islands thread's.
