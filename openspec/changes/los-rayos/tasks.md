# Tasks

## 1. Lightning as data and its cause

- [x] 1.1 `PoiData.draws_lightning` (false by default) and `pois/casuarinas.tres` sets it (D11); verify: a unit case lists the shipped POIs that draw lightning as [casuarinas]
- [x] 1.2 `weather/rayos.tres` (HAZARD, ISLAND, DURING_STATE, requires huracan and squall, STORM, chance 1 per parent state, STRIKE_TALLEST, 20 damage, interval 12 s, tell WARNING_MARKER, lead 1.5 s, names, description, hint) and `LightningTuning` with `resources/lightning_tuning.tres` (D1, D2); verify: the content validator passes, the speech checks pass on the new text, and a unit case finds the sky never makes `rayos` its weather over 40 phase rolls and a squall
- [x] 1.3 `DeathCause.LIGHTNING` ("el rayo") and its two lines in `death_one_liners.tres` (D10); verify: `test_death_lines.gd` (count 37) and a unit case reading the label

## 2. The keeper and the strike

- [x] 2.1 `LightningKeeper`: furnished by the island for a chain family a lightning weather lists, active from `lead_s` before a listed storm until it passes, the host's gaps from its own seeded dice (D3); verify: unit cases: no keeper on a reef or rocky key, none active before the last 30 s of the hurricane's warning, gaps between 9 and 15 s, the same seconds for the same seed and others for another, no strike after the storm passes
- [x] 2.2 Where a strike is marked: exposed and standing players, the grove within 3 tiles, the show strike when nobody is out (D4); verify: unit cases: a player on open sand is the spot, a player 2 tiles from the grove sends it to the grove, a crouched or sheltered player is never picked, nobody out puts it on the grove, an island with no grove puts it on land 6 tiles or more from everyone
- [x] 2.3 The fall: `warning_lead_s` after the mark, 20 health with the cause `lightning` to every exposed standing player within a tile, nobody crouched, diving, sheltered or downed (D5); verify: unit cases: standing at the spot loses 20, crouched keeps it, 2 tiles away keeps it, beside the grove when it is struck loses 20, the bolt falls between 1.4 and 1.5 s after the mark, a mark made just before the storm ends still falls
- [x] 2.4 `receive_mark` / `receive_fall` from the host, the `marked` and `fell` signals on every peer (D6); verify: covered by the net test in 4.2
- [x] 2.5 Import twice, smoke run, the new unit tests and the hurricane, weather and death-line tests (`test_el_ciclon*`, `test_world_sky`, `test_weather_cycle`, `test_death_lines`); verify: clean

## 3. Seen, heard and said

- [x] 3.1 `LightningView`: the crackle for the tell, the bolt with jags from the island and the serial, the burst, above the darkness layer; the flash, none with "Reducir destellos" (D7); verify: unit cases: the crackle is drawn until the fall, the bolt for 0.2 s and then nothing, two views of the same strike draw the same jags, no flash with reduced flashes
- [x] 3.2 The thunder on the fall, full near the viewed player and at the far level away from it (D8); verify: a unit case with a test audio sink hears `thunder` at each level
- [x] 3.3 `LightningWatch` on the run HUD: the near-strike line once per island, a bubble on this peer only or the notice row (D9); verify: unit cases: three falls within 6 tiles say it once, a fall 10 tiles away says nothing, a player who cannot speak (a last stand) reads it on the notice row
- [x] 3.4 Import twice, smoke run, the view, sound and HUD tests, the art checks; verify: clean

## 4. Through the game, the bot, the bands

- [x] 4.1 `test_los_rayos_solo.gd` (1 player, offline, through the shell on a storm key fixture journey: no strike before the last 30 s of the warning, a strike marked at the player, standing loses 20 with the cause `lightning`, crouching keeps it, 2 tiles from the grove sends the bolt to the grove, in the house nobody is struck and the bolt goes to the grove, the line once, a minute of the storm with no error)
- [x] 4.2 `test_los_rayos_net.gd` (host and client: the client sees the host's mark and fall at the same spot with the same jags, the client's player struck on both peers, a crouched client spared, a joiner mid-storm sees nothing old and the next strike)
- [x] 4.3 Run bot: every policy but the novice crouches while a strike is marked within 2 tiles; the table's `--lightning=0` (D12); verify: a careful run on a storm seed shows no lightning death with the crouch on, and `test_run_bot.gd` passes
- [x] 4.4 Bands: frozen worktree, the first 40 run seeds, heading `storm_family+main`, careful L against N, veteran L, no-still L, four L and N, novice L (D13); record the table in design.md; tune only lightning's numbers if L is out of band and N is not
- [x] 4.5 Docs: `docs/BESTIARY.md` lightning row (as built), `docs/ISLANDS.md` storm key (lightning built as), `docs/REFERENCE_DST.md` "Lightning" (what was borrowed), `TASKS.md` (the entry; content-batch-7's lightning struck); verify: they name what shipped
- [x] 4.6 Import twice, smoke run, the affected unit tests, the art tests and `openspec validate los-rayos`; verify: all clean

## Workflow follow-up

- PR after the quarry merges (one PR at a time), then archive with `/opsx:archive los-rayos`.
- Tell the coordinator when it merges: the storm key's hurricane strikes now; a test that keeps a player out in the storm key's storms must crouch or switch it off (`LightningKeeper.enabled`).
