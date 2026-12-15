# Design: el-dron

## Context

The docs quoted in the proposal: set piece 9, "The drone | Far chains, 10% | A US Coast Guard drone passes; wave (Miami fisherman odds ×2) or hide (nothing)"; `balsero-lore`, which kept it as written and left its "patrol plane" rework (addition 9: `cutter_us`, a plane that drops supplies) to the guardacostas-stealth work; `TASKS.md`, the fisherman's follow-ups. `docs/LORE.md` §6 and §7: since 2017 the US returns Cubans taken at sea, and rafters stranded on Bahamian cays were found from the air.

What exists:
- **Set pieces**: `SetPieceData` has place filters (chain families, chain ids, distance bands) that nothing reads for a set piece; creature spawn rules read the same three the same way (`CreatureSpawnRuleData`: families or ids, then the band). `SetPieceSites.rolled(piece, run_seed, journey_index)` is a set piece's own dice (never at run seed 0, never before `min_island`, pins win; the GUT hook holds every unpinned piece off). The living-room raft stands on a drawn island's named cell; the apagón is rolled by the resort's generator. `run_bot_table --set-piece=<id>:0|1` pins.
- **The fisherman** (`el-canal-68`): any of `EstrechoTuning.fisherman_flags` brings him to the Strait; a run flag set in play shows its `HudText.flag_lines` line on every peer, never on a join.
- **A keeper of a sky event**: `LightningKeeper` is a session child at the same path on every peer, furnished by the island, gone with its furniture; the host decides on dice seeded from the run seed and the island's number, and sends each event to the clients in the run; a view draws on a sky `CanvasLayer` and plays its sound through `AudioManager`.
- **Out in it**: `PlayerBody.storm_out_in_it()` (on the island, on one's feet, nobody's captive, not taken, not at sea) and `StormExposure.exposed` (no roof, no dry pit), the hurricane's and the lightning's rule.
- **Interaction**: `InteractionPicker.pick` takes the enabled interactables within a tile of the player that the player may use, the highest priority first, then the nearest; the prompt is the HUD's own pick with the same rule; a body's hold runs on the host from its intent.
- **Sound**: loops of the bank are asked for a level and a side (`AudioManager.set_loop_level`, `set_loop_pan`); recipes in `tools/audio/sounds.json`, built by `sfx.py`, every bank id in a mix tier.

## Goals / Non-Goals

**Goals:** the drone as the doc has it, on the far and final islands one stay in ten; a choice the party can see and make in the moment; the wave meets the fisherman; solo first; every peer the same.

**Non-Goals:**
- The patrol plane (`balsero-lore` addition 9: a plane that drops water and food, `cutter_us`): the lore change left it to the guardacostas-stealth work, and this change does not touch the coast guard.
- A cost to waving: the doc gives hiding nothing and waving the fisherman (D7).
- A drone over a crossing, or over a near island.
- A run-bot rule (D11).

## Reference games

- **Brogue CE**, `Time.c`, `currentStealthRange()`: how far monsters notice the player (14 in the light, halved in darkness or shadow, halved after resting). **Borrowed:** whether one can be seen depends on where one stands: a roof, a pit or the water hides a player from the drone. **Rejected:** a range that grows and shrinks; the drone sees a wave within its sight, and nothing else.
- **Shattered Pixel Dungeon**, `actors/mobs/npcs/Ghost.java`, `Ghost.Quest.spawn`: the sad ghost is rolled on a band of depths (2 to 4), once a run, with odds that reach certainty by depth 4. **Borrowed:** a rare meeting rolled on a band of islands, worth something only to a party that engages. **Rejected:** odds that rise to certain: the drone stays one far stay in ten, so most runs never see it. `levels/traps/AlarmTrap.java`, `activate()`, beckons every mob on the level to the spot. **Rejected:** the drone calls nobody to the island; what a wave brings comes later, at sea, and is a friend.
- **DCSS**, `shout.cc`, `yell()`: the player's own shout, a deliberate noise that calls allies and wakes what hears it. **Borrowed:** the wave is a deliberate act to be noticed, and nothing notices a player who does not make it. **Rejected:** waking foes.
- **DST** (wiki "Meteor"): a meteor's shadow grows on the ground as it comes, so players can step aside. **Borrowed:** a thing in the sky drawn over its shadow on the ground, so players read where it is above the island. **Rejected:** harm from above.

## Decisions

**D1. A set piece of its own, rolled on each far stay.** `set_pieces/the_drone.tres` (the manifest's id): the island context, `distance_bands` [far, final], `chance` 0.1, `once_per_run` false. The island furnishes the drone's keeper when the piece fits its chain (`SetPieceSites.fits`, D2) and its roll holds for the island (`SetPieceSites.rolled`). Why every far stay: the doc gives a chance per far chain, not per run; a second pass in a run (about 1 run in 100 reaches both rolls) only brings the same flag again. Islands 5 and 6 are the far ones (the storm key or the shipwreck, then the last bar or the buoy), so about one run in five that takes the storm key sees it, and one in ten of the others.

**D2. The place filters, read.** `SetPieceSites.fits(piece, chain)`: the chain's family among the piece's families or its id among its ids (both lists empty: any chain), and its band among the piece's bands (empty: any). No chain (a drawn island) fits only a piece with no filter. The same reading as the creature spawn rules, so a later set piece ("Coast", "Village cay") is a data change.

**D3. When it comes.** At a moment on dice of its own (`hash([run seed, island number, the piece's id, "when"])`) between 40 and 100 s after the island is furnished. Why then: early in every stay. The storm key's hurricane is warned at the landing and comes 150 s later, its lightning 30 s before that; the last bar floods 360 s after the landing; parties often land at night (they leave in the dark), and the drone flies at night too, with its light. The host starts the pass: a client follows the host's pass and never starts one of its own, so a client whose island loaded late does not fly a second drone.

**D4. Whom it comes for, and its flight.** At the start the host picks, with dice of its own, one of the players out on the island (`storm_out_in_it`), in peer order; with nobody out, the middle of the island. The same dice give a heading (an angle) and a turn (left or right). The flight is a pure function of the point, the heading, the turn and the tuning (`DroneFlight`): in along the heading from 28 tiles beyond the circle, round a circle of 5 tiles about the point for 18 s, then off along the heading for 28 tiles more than the circle's radius; 2.5 tiles a second (about 40 s in all). Why a circle: a drone that circles over someone reads as "it has seen us" and gives the party time to choose, where a straight pass is gone in seconds; why over a player: a drone that came where nobody stands would be missed. The point stays where the player stood when it came: it does not follow anyone.

**D5. The wave.** Every peer keeps one wave point per player (`DroneWave`, `Wave_<peer>` under the keeper), moved onto its player's body each frame, so the host's hold on any body and each peer's prompt find it within reach. It is offered to its own player only (`usable_by`), while the drone flies with no wave seen yet, when the player is out in the open (out in it, exposed: not on a roofed cell or in a dry pit; not swimming or diving) and within 9 tiles of the point under the drone (the point on the ground, not the drawn drone). Prompt `wave_drone`: "Saludar" "al dron". Priority −1: anything else within reach wins (a palm, a pick-up), so a player steps aside to wave. Hold 1.5 s: long enough that a press meant for something else never completes a wave by accident (the run bot lets go of a pick-up's press after 1 s), short enough for an 18 s circle. When the hold completes on the host, the keeper reads the same rule again with the drone where the host has it.

**D6. A wave seen.** The first wave seen sets the run flag `pescador_dron` (`DroneTuning.flag`), marks the pass answered (no wave is offered after it), and the drone blinks green and dips for its last seconds. The flag is the Strait's third fisherman flag (`EstrechoTuning.fisherman_flags`), with its line: «El dron les dio una vuelta encima y se fue pa'l norte. Esa noticia llega a Miami antes que ustedes.» The doc's "odds ×2" was written when the fisherman was a chance on the final chain; since `el-canal-68` (its D1) he comes whenever met, so there are no odds to double, and the wave is a third way to meet him.

**D7. Hiding is nothing.** A player who hides (under a roof, in a pit, in the water) or does not wave changes nothing, and the drone calls no patrol, lays nothing and moves nothing: the doc's "hide (nothing)". The choice is the party's not knowing: the line asks «¿Lo saludan o se esconden?», and a balsero knows the Americans send back whoever they catch at sea. When it flies off with no wave seen, every peer reads «El dron se perdió pa'l norte.»

**D8. Drawing.** A hand-drawn quadcopter (a white body, four rotor discs, a red light; two frames, the rotors turning; no facing to draw), 36 px above the point under it, on the island under the rain (z 9; the rain overlay is 10), and its shadow (the 12×7 shadow) on the ground at that point. Its light blinks on a sky layer (as the lightning's), so at night it shows where the drone is when its body is dark; after a wave seen it blinks green and the drone dips 12 px for 1.5 s. Drawing only.

**D9. Sound.** A new loop, `drone_buzz` (rotor whine: detuned square and saw partials near 200 Hz with a fast flutter), asked of the audio service each frame by the view: full within 6 tiles of this peer's player, fading to nothing at 30, from the drone's side (by its x on the screen); 0 when the pass is over or the view leaves. Its recipe, bank entry, mix tier and licence as every generated sound.

**D10. Network.** `DroneKeeper` (`Dron` in the session) on every peer from the same roll. The host sends `receive_pass(point, heading, turn)` to every client in the run when the pass starts (each shows the line), `receive_seen()` when a wave is seen, and on `join_state_sent` a joiner or a player back in the run gets `receive_pass_state(point, heading, turn, seconds flown, seen)` while a pass is on: the drone flies on from there and no line shows. A client's wave is its body's hold on the host (the host keeps a wave point on every body); the flag goes as a run flag. Clients count the pass's seconds themselves from the host's message. Solo: nothing is sent.

**D11. No run-bot rule; measured.** The bot never waves: a wave is the fisherman's flag, measured in `el-canal-68` D11 with `--flags=pescador_radio`. The bot reports the passes it saw (`RUNBOT drone`), so a measure shows the drone flew. BANDS_HERE

**D12. Checks.** The content check reads the drone's tuning: its set piece exists and fits some band, its flag is one of the Strait's fisherman flags, its numbers are positive (a wave's sight wider than the circle, so a player under it can always wave). Tests: data, filters, dice, flight, the wave's rules and the flag (`test_el_dron.gd`); one player through the shell on the storm key (`test_el_dron_solo.gd`); a host, a client's wave and a joiner mid-pass (`test_el_dron_net.gd`).

## Risks / Trade-offs

- A free fisherman for a wave: the drone is rare (about one run in five or ten), and he only takes the last patrol's place; measured in `el-canal-68` D11.
- A player busy at a palm or a pick-up while the drone circles sees no wave prompt until they step away; the line asks the question first, and the circle lasts 18 s.
- A client's drone runs a round trip behind the host's; a wave near the edge of its 9 tiles may be refused on the host. The circle keeps a player under it 5 tiles from the point.
