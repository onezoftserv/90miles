# Proposal: alfredo

## Why

With Marisol (`marisol`) the lot holds five companions. `docs/CHARACTERS.md` lists Doctor Alfredo next: 67, he left in 1994, lived 25 years in Hialeah, came back in 2019 to bury his mother and could not get out again when the borders closed. His skill is a full Médico: he identifies every plant, heals at twice Dayana's rate and reads expired medicine. His need is his heart: he cannot run or swim far, and he needs a pill each day or loses 20 health. If he makes it he speaks at the pier; if he dies his bag of pills is on the empty chair.

## What Changes

- **Alfredo is content** (`resources/npcs/alfredo.tres`, `dialogue/alfredo_talk.tres`, `dialogue/alfredo_libreta.tres`, `scenes/npc/looks/alfredo.tres`). His rule stands him on the rocks of a reef cay, island 5 or 6 (no lighthouse key is built), chance 0.2, through the lot. His block holds company, HEAL_PER_NIGHT 60 (Dayana's 30, doubled), the new ability IDENTIFY_PLANTS, no running, a longest swim of 20 tiles, and a daily dose of the new item `pastillas_vencidas` (3 when met, 7 at most, 20 health a dawn without).
- **The lot of six**: Dayana and El Chino 0.4, Yusnavy and Tania 0.25, Marisol 0.25; seeds 1 to 400 meet 1/2/3 in 174/126/100.
- **New pure fields**: `CompanionData.daily_item_id`, `daily_item_start`, `daily_item_max`, `daily_miss_health`, `Ability.IDENTIFY_PLANTS`; `max_swim_tiles` gets its first reader.
- **The pills**: `items/pastillas_vencidas.tres` (an own-work icon drawn to the master palette), sold by Mirta (island 4) and Tito (island 6). The state contract gains `doses` (synced on the body); at each dawn ashore with the party he takes one and says so, or loses 20 health and does not heal by himself while he has none; a player holding the pills hands one over through his talk point ("Darle las pastillas a Doctor Alfredo"). His badge says "Sin pastillas" (new need DOSE, after HURT).
- **The plants**: beside him (his skill range, 6 tiles) a player's item card shows an unknown plant's notes (`CompanionSkill.identifies_at`, read from the synced bodies on every peer).
- **The swim**: a swimmers' route longer than his longest swim is refused (`CompanionKeeper.swims_too_far`), with his `refuse_vessel` call and the launch warning.
- **The ending**: *Todos* and *Los que llegamos* gain a `pier` slot after the pier line: he speaks at the pier. Dead, his bag of expired pills is on the empty chair; left behind, someone says "en Hialeah" and goes quiet.

## Solo

One offline player meets him on the rocks of a late reef cay, keeps him, rests beside him (60 health a night), reads the manzanillo's card beside him and not away from him, sees him take a pill at dawn and, out of them, lose 20 health and ask for them; hands him the expired pills; sees the launch prompt name him for the long swim; rafts on with him and lands: *Todos*, with his speech at the pier. Out of pills for five dawns he dies and his bag is on the chair; a swim leaves him behind. `test_alfredo_solo.gd` plays it through the real shell on a real reef cay; `test_alfredo.gd` holds the pure rules and the lot of six; `test_alfredo_net.gd` checks a client's talk, the pills handed over by the client, the client's card beside him, and a pill-less dawn decided on the host and seen on the client.

## Out of scope

- An identify game for plants (unknown looks per run); the card's notes are what "identifies" means today.
- A lighthouse key chain and Caridad.
- Expired medicine for players (the pills have no use of their own).
- AI lines (handwritten in v1).
