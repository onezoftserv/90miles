# Design: el-chino

## Shape

El Chino rides on Papo's framework and Dayana's lot (`papo`, `dayana`). He adds three small pieces:

- **A placement terrain**: `NpcSpawnRuleData.stand_terrains`, so he stands in the scrub.
- **A fear**: a host-set `afraid` flag on the companion state, from fire, night and range.
- **Stealth through the existing seam**: the spot meter's Stealth bonus already took modifiers; now companions feed it.

## Decisions

1. **Where he stands.** Decided: on island 2, the coast cay, in the scrub nearest its landing, because the character is "found on a mangrove island hiding from a patrol", and no mangrove chain is built. The coast cay is the run's coast island with brush (its `g` scrub patches, terrain SCRUB, where a crouching player hides). It is the first island a patrol watches, and it is "a chain not yet used for a companion" (Dayana has the reef cays, Papo the wreck). His rule names islands 2 to 2 rather than a chain, because the coast cay is a handmade layout and `chain_ids` names chains. The journey always makes island 2 the coast cay.
2. **Standing in the scrub.** Decided: a new pure field, `NpcSpawnRuleData.stand_terrains`, which `NpcPlacement.cell_for` honours (the nearest free reachable dry cell of those terrains, past the landing gap). The alternative, a POI, would have needed a POI in a handmade layout. An island with no such cell does not stand him (the cell comes back empty), as for any NPC.
3. **The lot with two.** Decided: his rule's chance 0.6 (the value `NpcSpawnRuleData` documents for him), through `CompanionLot`. With Dayana also at 0.6 and the lot's floor, each of them stands in about 2 runs in 3 and both in about 1 in 3 (271, 264 and 135 of seeds 1 to 400, bounded in `test_el_chino.gd`), plus Papo where the wreck rolls: 1 to 3 companions a run.
4. **The skill: through the Stealth seam.** Decided: PATROL_SPOT_TIME ADD 1.5 s (a `ModifierData` in his block), applied to every player within his `skill_range_tiles` (6). `SpotMeter.stealth_bonus_s` already summed PATROL_SPOT_TIME ADD modifiers, with the note "a seam: no modifier source feeds it yet". `CompanionSkill.modifiers_near` is that source. It is called by `PatrolWatch.step` (the host's meters, boats and soldiers alike) and by `PlayerBody.spot_fraction` (every peer's eye, from the synced bodies). Beside him the boat's 2 s spot takes 3.5 s: "patrols take longer to spot the party", not never. The best modifier per companion is passed, so his own two would not stack, and nothing else feeds the seam.
5. **He is not hidden himself.** Decided: patrols see no companion in v1 (`papo` decision 7), so his stealth covers the players beside him and the question of hiding him never comes up. Recorded as follow-up 6.3.
6. **The need: afraid of a fire at night.** Decided: each host step, a companion whose block has `fire_fear_tiles > 0` is `afraid` while it is night (the session's day phase) and a lit fire of its peer (the lit fires group) is within that many tiles. The flag is in the companion state contract (`afraid`, a bool, absent means not afraid) and synced on the body, so every peer's badge and aura agree with the host's.
7. **What fear does.** Decided: while afraid he carries `candela_de_noche` (−0.1 Ánimo/s within 6 tiles, no company) in place of his company, because "refuses fire at night" fights "the party's heat and morale needs" best through morale. The rate is the same as Papo's dry flask and the fear aura (`miedo`). He does not walk off, because a companion that leaves the camp each night is lost on the next crossing, and the brief allows either. A night by a fire beside him costs about 15 Ánimo (−0.1 over the 150 s night) unless the party sleeps under a roof, lights the fire away from him (more than 6 tiles), or sleeps cold. That is the trade.
8. **The badge.** Decided: a new need FIRE ("Apaguen esa candela" / "Put that fire out"), after thirst and wounds and before Papo's flask, because a fire is the party's to put out now, while thirst and wounds come first. The word is data in `companion_badge_tuning.tres`.
9. **Fear radius 6.** Decided: 6 tiles, a little more than the fire's own sleep radius (5), so sleeping beside the fire with him two tiles off always frightens him. A camp fire 7 tiles from where he stands does not.
10. **By day.** Decided: no fear by day, because the fear is of being seen at night; a cooking fire at noon is fine (the patrol's daytime eyes are the launch rule's business).
11. **Ending: the credits.** Decided: `ending_todos.tres` gains a last slot, `credits`, which he fills when he arrives: a narrator line with his summary of the crossing and his own closing line ("Fin de la transmisión"). CHARACTERS says "he narrates the *Todos* ending credits", and the scene has no credits roll, so the last words of the scene are his. With nobody filling it, Todos reads as before. Lost, he fills the existing `empty_chair` slot: an internet card, scratched and never used.
12. **Flags.** Decided: `companion_el_chino_alive` and `companion_el_chino_left_behind`, as the others.
13. **Art.** Decided: composed from the tracked people parts (`body_man`, skin row 1, `outfit_tee_shorts`, `hair_7`) with a grey ramp from the master palette (heather, dim grey, smokey ash, valhalla): a man who does not want to be seen. No new pixels.
14. **Voice.** Decided: the fastest talker, *socio* in every line, slogans used ironically. The slogans are invented in the official style («¡Conectados con la Revolución!», «Navegar es tarea de todos»), so the satire is of the system and quotes no real person. The CDR (the block committee) is an institution, named as daily life. Swearing lines carry soft variants.
15. **Run bot.** Decided: no bot rule. He stands in the scrub off the landing and joins only on a talk the bot never makes.

## Reference games

`reference/` is cloned. Ideas and structure only; nothing copied.

- **Brogue CE**, `src/brogue/Time.c`, `currentStealthRange`: the player's stealth range is a base, halved in the dark and changed by gear. Borrowed: stealth as an adjustment to how fast or far a watcher notices, not invisibility. Rejected: a range number (ours is a spot time).
- **DCSS**, `crawl-ref/source/player.cc`, `player_stealth`: stealth is a sum of contributions (skill, gear, status). Borrowed: a companion is one more contribution to the same sum (`SpotMeter.stealth_bonus_s`), with no new meter.
- **Shattered Pixel Dungeon**, `actors/hero/Hero.java`, `stealth`: a hero stat that items and talents add to. Borrowed: the bonus is a plain additive term. Rejected: per-turn noticing rolls.
- **Brogue CE**, `src/brogue/Monsters.c`, `monsterAvoids`: creatures avoid burning cells. Borrowed: a companion with a reason to dislike fire. Rejected: pathing around it (he grumbles where he is; follow-up 6.2).
- **Don't Starve Together**, wiki pages *Sanity* and *Campfire*: light near you at night keeps sanity up and darkness drains it. Inverted for him: a fire near him at night drains everyone's Ánimo, because to a man hiding from patrols a fire is a beacon. Rejected: the darkness drain and the light's numbers. Our notes in `docs/REFERENCE_DST.md` ("Sanity") describe the aura model we already use for Ánimo.

## Risks

- A solo player who sleeps by a fire every night beside him loses about 15 Ánimo a night. That is the intended cost, and the badge and his line say what to do.
- The coast cay is always island 2. If the journey changes, his rule's island range moves with it.
- Patrols ignore companions, so he never draws the patrol himself.
