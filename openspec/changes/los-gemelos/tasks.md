## 1. The drawing

- [ ] 1.1 Draw `resources/islands/variants/sandbar_gemelos.tres`: the two bars (1,650–1,800 land cells, four or more brush patches of 8–15 cells), the channel (shallows 4–6 wide, open to the sea at both ends), the ford (2 cells between beach spits, in the channel's east half), the hut block and note on the north bar, the flotsam line, raft site and tide pools on the south bar, palms, driftwood, dry grass, the starts (`S` by the hut; `1`, `3` north; `2`, `4` south, 20–30 tiles apart in join order), the stingray glyph `R` ×4 (2 cells from land, 4 from the ford), the ford's sign `m`; legend, pick-ups, signs, palms (7 coconuts, two nest palms), routes and parajes as the crescent's; names, description, landing line.
- [ ] 1.2 `sandbar.tres` lists the variant `gemelos` (0.5, the layout, names, description, landing line).

## 2. Tests start on the crescent

- [ ] 2.1 `tests/hooks/pre_run.gd` pins the sandbar's standard when each script starts and after each test ends; a note in the hook says a test that wants the twin bars pins them in `before_each`.
- [ ] 2.2 The co-op whole-run check (`tests/manual/coop_full_run.gd`): see which island 1 its seed draws; if the twin bars, make its steps work there.

## 3. Tests

- [ ] 3.1 `test_los_gemelos.gd`: the layout loads (counts, land cells, brush patches, shade, signs, tide pools, raft site, stingray posts), reach from every spawn, the starts (solo by the hut, co-op split and spaced), the ford in the tide band (a dry way at low tide, none at high), the stingrays' cells, the draw over 400 seeds, a standard sandbar unchanged over 40 seeds, a client builds the host's twin bars from its text.
- [ ] 3.2 `test_los_gemelos_solo.gd` (1 player, offline, through the shell): the start, the line and the map name, the ford's sign, the ford dry at low tide, a stingray stings a swimmer and not a crouching one, the raft built from both bars.
- [ ] 3.3 `test_los_gemelos_net.gd` (host and client): the same twin bars, the two start on different bars, a client's take on the other bar goes through the host.

## 4. Run bot, bands, docs

- [ ] 4.1 Run bot on the twin bars (seeds 1–3): no stuck agent, crosses the channel; a rule only if needed.
- [ ] 4.2 Bands (design D14) in a frozen copy; tune the twin bars only if out of band.
- [ ] 4.3 Docs: `docs/ISLANDS.md` (sandbar, Chain variants "Built as"), `TASKS.md`; design.md "Bands".
- [ ] 4.4 Final checks: import twice, smoke, the affected GUT batch (every test that starts a shell, run with the hook), `openspec validate los-gemelos`.
