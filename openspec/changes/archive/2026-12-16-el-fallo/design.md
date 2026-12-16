## Context

Set piece 17 of `docs/ISLANDS.md`: "El pilote. Final sandbar, 50%. A piling six tiles offshore with an official board; read it (morale +5 on first read) for a ruling on whether a piling is land. Tomás or Ramón in the party adds an exchange." `las-noventa-millas` built the piling as a POI of the final bar (`el_pilote`, `OFFSHORE` 6 tiles, its chain row at 0.5) and its board as "A POI's sign": the layout writer gives the anchor a sign glyph, the island's text writes a `sign <glyph> <look> <es> <en>` line, `SandbarIsland` stands an `IslandSign` there, and pressing E opens the ruling in this peer's sign note. A flavour sign changes nothing by rule ("Flavour signs"), and nothing on the host ever hears that a sign was read: the note is local (inventory-hud "Sign note"). The painted slogans (`las-consignas`) are the one sign whose reading matters, through a keeper that hears the note open and tells the host.

## Goals / Non-Goals

**Goals:** the +5 Ánimo on each player's first read of the piling's board, decided on the host from data; solo first; every peer; nothing else of the bar, its dice or any other sign changes.

**Non-Goals:** Tomás's or Ramón's exchange at the piling (the companions and endings threads'; this change leaves them a run flag to hang it on); a new set piece file (below); a longer ruling or pages (the board's line already fits the note's 8 lines).

## Decisions

### D1. The reward is data on the POI's sign
`PoiData.sign_read_effects: Array[EffectData]`, in the POI's "Sign" group: effects the host lands on the player who reads the sign, each under its own `limit`. The piling's: `METER_ADD` Ánimo +5, target `ACTOR`, limit `ONCE_PER_RUN`; and `SET_FLAG` `pilote_leido`. "On first read" is the limit's claim: `EffectApplier.apply` claims a limited effect in the run record keyed by the effect and the body it lands on, so each player's first read lifts their Ánimo and a second lands nothing, the way a found text's Ánimo is each player's first read (`Lectura`). Rejected: a field "first read Ánimo" of its own, which would repeat what the limit already says; and using the POI's unused `interact_effects`, whose words ("the main interaction") name no moment.

### D2. The sign knows its POI, in the island's text
The host must know which sign was read and whose it is. `IslandSignData.poi_id` is set by the layout writer for a POI's sign and written as a fifth word of the `sign` line, only when set; the parse reads it back and refuses an id the catalog has no POI for. `SandbarIsland` gives the node its `poi_id`. The islands that carry a POI's sign (the piling's bar, the blue hole's reef, the buoy) get a new text and so a new hash; ground, pick-ups and every dice are unchanged, and no recorded hash names one of them (the recorded hashes are standard reefs'). A layout's own signs (the sandbar's, the village's) and a dressing's carry none and keep four words. Rejected: knowing the board by its look (`pilote`), because drawing never changes the simulation; by its text, which a translation can change; or keeping the id in memory only (`emit` sets it but `write` drops it), which the fallback island, written and parsed back, would lose.

### D3. The sign tells the host, by an RPC of its own
`IslandSign` stands at the same path on every peer, so it can carry its own message: when this peer's sign note opens at a sign (`SignNote.open`), the note tells the sign (`IslandSign.note_opened`), and a sign whose POI names read effects sends `read` to the host (`rpc_id(HOST_ID)`, `call_local`, so the host's own player and solo run it at once). The host takes the sender's own body, checks it alive, not downed, not off the island and within `PlayerBody.HOLD_REACH_PX` of the sign (the reach the host holds every interaction to), and lands each read effect with `EffectApplier.apply(effect, body, null)`. Any other sign sends nothing. Rejected: an `NpcRole` that listens to the note like `ConsignaKeeper`: the board is nobody's, and a role would add a keeper only to forward one message the sign can send itself.

### D4. No set piece file
The piling already stands as the bar's POI at its chain row's 50% (`las-noventa-millas`), on the POI dice, so the island is the same with or without this change. A `SetPieceData` for it would be a record nothing reads, or a second 50% roll. `CONTENT_MANIFEST.md` marks `el_pilote` done as that POI with its reading's Ánimo. The early plan (`balsero-lore`'s design: `set_pieces/el_pilote`, read as `OPEN_TEXT fallo_del_pilote`) came before signs had a note: the ruling is the board's own line, so no found text `fallo_del_pilote` is made, and the manifest's texts line says the ruling ships as the board.

### D5. The flag for the exchange
`pilote_leido` is set by the first read of anyone, on the host, and mirrored to every peer as every run flag. Nothing reads it here; it is the hook for Tomás's or Ramón's exchange, which the companions and endings threads own (told to them through the coordinator).

### D6. Solo and every peer
Solo: the lone player swims out (the board stands in the flats, six tiles from the sand), reads it and gains 5 once. Co-op: each player's first read is their own +5; the Ánimo reaches the reader's screen through the meters' sync and the flag through the run record's mirror; a teammate's note stays on the reader's screen. A joiner reads it like anyone. A client reports nothing but the read itself; the host checks its own copy of that client's body.

### D7. The run bot
The bot never swims out to read a sign (`tests/helpers/run_bot.gd` has no sign rule), so its runs cannot meet the reward; what the change could move is the text of the islands with a POI's sign. Measured with `run_bot_table` on the shipped journey in frozen worktrees, this change against its base (el-fardo), the same seeds: careful (attentive, sight 11), seeds 1–20: 10/20 → 10/20; four players, seeds 1–10: 4/10 → 4/10. All 30 runs are identical (path, end, cause, game seconds, stays); the bot reached the final island in 21 of them. Nothing tuned: +5 Ánimo once a run is the design's number, and it lands only on a player who swims out to read.

## References

- **Shattered Pixel Dungeon, `Document.findPage()` / `readPage()` (`journal/Document.java`)** — borrowed: a page has a found state and a read state, and only the first read moves it on; later reads still show the text. Rejected: a journal that keeps the page; the board stays on its piling.
- **DCSS, `describe_feature_type()` (`describe.cc`)** — borrowed: examining a feature shows its flavour text in a window of its own. Rejected: that examining never changes anything; here the first read lifts the reader.
- **Brogue CE, `describeLocation()` (`Movement.c`) and `flavorMessage()` (`IO.c`)** — borrowed: the joke is carried by the text of a place alone. Rejected: text with no effect at all, since the design asks for a small reward.
- **Don't Starve Together, [Sanity](https://dontstarve.wiki.gg/wiki/Sanity)** — borrowed: small, one-off sanity gains for a pleasant moment. Rejected: repeatable gains from the same source; here once a run per player.
- **DST, [Sign](https://dontstarve.wiki.gg/wiki/Sign)** — rejected: signs the players write; ours are written by the game, one ruling, signed by nobody.
- **`las-consignas`** — reused idea: a sign's reading heard on the reader's peer and checked on the host. **`el-caserio`** — reused whole: an effect's limit claimed in the run record.

## Risks / Trade-offs

- Three kinds of island get a new hash (D2): harmless to play (the host and every peer write the same text), and no recorded hash is theirs; the bands check nothing else moved.
- A client whose note opens just as it swims out of reach is refused by the host's own reach check: the read lands nothing and can be repeated.
- `SignNote` now tells its sign it opened: a small coupling of the HUD to the sign, kept to one call that does nothing for every sign but a POI's with read effects.
