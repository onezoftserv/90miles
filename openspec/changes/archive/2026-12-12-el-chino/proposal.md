# Proposal: el-chino

## Why

With Papo (`papo`) and Dayana (`dayana`), the companion lot holds one companion, so every run meets Dayana and nobody else from the lot. `docs/CHARACTERS.md` lists El Chino next ("El Chino — AI"): from Havana's Chinatown, a seller of black-market internet cards who knows every slogan ironically, found hiding from a patrol. His skill is stealth (patrols take longer to spot the party), and his need fights the party's own: he refuses fire at night, while a fire is what lets the party sleep. If saved, he narrates the end of *Todos*. With him in the lot a run meets one or both of them, plus Papo where the wreck rolls: one to three companions, as the design asks.

## What Changes

- **El Chino is content** (`resources/npcs/el_chino.tres`, `dialogue/el_chino_talk.tres`, `dialogue/el_chino_libreta.tres`, `scenes/npc/looks/el_chino.tres`): 34. His rule stands him on island 2, the coast cay (chance 0.6, through the lot), on the nearest scrub cell to the landing (new `NpcSpawnRuleData.stand_terrains`, read by `NpcPlacement.cell_for`). His block holds company, PATROL_SPOT_TIME +1.5 s within 6 tiles, a fear of fire within 6 tiles at night (new `CompanionData.fire_fear_tiles` and `fire_fear_aura_id`), one seat and two ending roles. His look is composed from the people parts with a black-market grey ramp.
- **His skill**: the spot meter's Stealth seam (`SpotMeter.stealth_bonus_s` modifiers) is fed with the PATROL_SPOT_TIME modifiers of the living companions near the player (`CompanionSkill.modifiers_near`). This happens on the host in `PatrolWatch.step` and on every peer in `PlayerBody.spot_fraction`. Beside him a patrol's 2 s spot takes 3.5 s.
- **His need**: each host step, a companion that fears fire is `afraid` while a lit fire burns within its fear range at night. The companion state contract gains `afraid` (synced on the body). While afraid he carries the new `candela_de_noche` aura (−0.1 Ánimo/s within 6 tiles, no company) instead of company, his badge says "Apaguen esa candela" (new need FIRE), and a talk plays his `fire_afraid` lines.
- **The ending**: `ending_todos.tres` gains a last `credits` slot. El Chino arrived narrates the end ("Fin de la transmisión"). Lost, his unused internet card lies on the empty chair in *Los que llegamos*.

## Solo

One offline player meets him in the coast cay's scrub, keeps him, is spotted slower beside him, learns that a fire near him at night sinks their Ánimo (a roof, a cold camp or a fire kept away from him are the answers), rafts to the reef with him and lands with him: *Todos*, with his narration last. `test_el_chino_solo.gd` plays all of it through the real shell on the real coast cay, and his death and his being left behind. `test_el_chino.gd` holds the pure rules and the lot with two companions. `test_el_chino_net.gd` checks a client's talk, his fear decided on the host and seen on the client, his stealth read from the synced body on the client's own eye, and a joiner.

## Out of scope

- A mangrove chain (none is built; see design.md).
- Patrols seeing or capturing companions.
- His walking away from the fire, and the other companions (Marisol and the rest).
- AI lines (handwritten in v1).
