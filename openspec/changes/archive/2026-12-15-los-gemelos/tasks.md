## 1. The drawing

- [x] 1.1 Draw `resources/islands/variants/sandbar_gemelos.tres`: the two bars (1,650–1,800 land cells, four or more brush patches of 8–15 cells), the channel (shallows 4–6 wide, open to the sea at both ends), the ford (2 cells between beach spits, in the channel's east half), the hut block and note on the north bar, the flotsam line, raft site and tide pools on the south bar, palms, driftwood, dry grass, the starts (`S` by the hut; `1`, `3` north; `2`, `4` south, 20–30 tiles apart in join order), the stingray glyph `R` ×4 (2 cells from land, 4 from the ford), the ford's sign `m`; legend, pick-ups, signs, palms (7 coconuts, two nest palms), routes and parajes as the crescent's; names, description, landing line.
- [x] 1.2 `sandbar.tres` lists the variant `gemelos` (0.5, the layout, names, description, landing line).

- [x] 1.3 Hazards in the shallows (design D15): `StaticHazard.touching` counts a swimmer or diver on a SHALLOWS cell as wading (`wades`, the body's own terrain); `shuffles_past` reads `keeps_low` (crouch, crawl, a dive, or a swim with crouch still held).

## 2. Tests start on the crescent

- [x] 2.1 `tests/hooks/pre_run.gd` pins the sandbar's standard when each script starts and after each test ends; a note in the hook says a test that wants the twin bars pins them in `before_each`.
- [x] 2.2 The co-op whole-run check (`tests/manual/coop_full_run.gd`): see which island 1 its seed draws; if the twin bars, make its steps work there. (Its `--seed=1` draws the twin bars at island 1's own index; the script's island 1 steps pass there unchanged. When four play, the island before the late joiner's sends the raft rather than a boat, so the locker reaches the late joiner: design D12.)
- [x] 2.3 A fire of the island left behind is no smoke or firelight (design D16): `WorldEvents.smoke_sources` and `CreatureWorld.lit_fires` skip a node queued for deletion or hanging from one. Verified by `test_world_events.gd` and the four-player co-op check on seed 1.

## 3. Tests

- [x] 3.1 `test_los_gemelos.gd`: the layout loads (counts, land cells, brush patches, shade, signs, tide pools, raft site, stingray posts), reach from every spawn, the starts (solo by the hut, co-op split and spaced), the ford in the tide band (a dry way at low tide, none at high), the stingrays' cells, the draw over 400 seeds, a standard sandbar unchanged over 40 seeds, a client builds the host's twin bars from its text.
- [x] 3.4 `test_los_gemelos_bajo.gd`: real steps through the movement model on the creature rig: a swimmer in the shallows is pricked by urchins, a swimmer in deep water passes over, a plain walk into the shallows is stung by the stingray, crouch held through the shallows (a dive) shuffles past it, and so does a swim with crouch held after the dive ran out; a diver is pricked by urchins; worn sandals keep a wader safe.
- [x] 3.2 `test_los_gemelos_solo.gd` (1 player, offline, through the shell): the start, the line and the map name, the ford's sign, the ford dry at low tide, a stingray stings a swimmer and not a crouching one, the raft built from both bars.
- [x] 3.3 `test_los_gemelos_net.gd` (host and client): the same twin bars, the two start on different bars, a client's take on the other bar goes through the host.

## 4. Run bot, bands, docs

- [x] 4.1 Run bot on the twin bars (seeds 1–3): no stuck agent, crosses the channel; a rule only if needed. (Needed: it swims round a seen hazard in the water, design D13.)
- [x] 4.2 Bands (design D14) in a frozen copy; tune the twin bars only if out of band.
- [x] 4.2b The shallows fix on its own (D15): careful and veteran lanes, crescent pinned, without the fix against with it; the numbers go in the PR.
- [x] 4.3 Docs: `docs/ISLANDS.md` (sandbar, Chain variants "Built as"), `TASKS.md`; design.md "Bands".
- [x] 4.4 Final checks: import twice, smoke, the affected GUT batch (every test that starts a shell, run with the hook), `openspec validate los-gemelos`.
