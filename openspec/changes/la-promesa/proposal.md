# Proposal: la-promesa

## Why

A co-op party has a second chance built in: a teammate drags you and stands you up. A lone balsero has only the 12 s last stand and whatever he carries. The DST study's "La promesa" row asks for the trade that gives one back, at a price paid in advance: give up part of your maximum Salud now for one time of getting up alone later. It needs a maximum Salud, which the game did not have.

## What Changes

- **Maximum Salud.** Every player has a maximum Salud, 100 at the start of a run (`survival_tuning.tres` `max_health`). Salud never rises past it. It is synced with the player like the other meters.
- **The promise.** Beside the Virgencita's niche (the `virgen_del_cayo` set piece of animo-auras) there is a candle stub on the sand. A living player on their feet who has made no promise this run holds interact there for 3 s ("Hacer una promesa ante el nicho (te cuesta Salud)"): their maximum Salud drops by 20 for the rest of the run and they are owed one time of getting up alone.
- **Keeping it.** When that player would fall with nobody to help, the promise stands them up once with 15 Salud and is spent.
- **One a run, each for themself.** A second promise is refused; the prompt goes away. It is refused while down or dead, and when the maximum would fall under 40.
- **HUD.** No new row and no number: inside the Salud bar the part given up is dark, with a small candle in it, lit while the promise is owed and out once it was kept. The player who made it reads one line on the notice row when it is made and when it is kept.

## Solo and co-op

- **Solo (exactly 1 player, offline; also the last one alive):** nobody can revive them, so the promise is the revive co-op gets from teammates. It is kept the moment Salud reaches 0: no last stand, they are simply up with 15 Salud. This also holds at sea, where a solo player has no last stand at all. After it, the ordinary last stand is what is left.
- **Co-op (a teammate alive):** the player goes down as always and teammates can drag and revive them. A revive leaves the promise owed. Only if the downed timer ends with nobody having helped does the promise stand them up, in place of dying.
- The Medalla's free revive, when a player has one, is used first.

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Maximum Salud | 100 | `survival_tuning.tres` `max_health` |
| Cost | 20 maximum Salud | `promesa_tuning.tres` `health_cost` |
| Salud on getting up | 15 (a teammate's revive gives 30) | `rise_health` |
| Lowest maximum after it | 40 | `floor_max` |
| Hold | 3 s | `hold_s` |
| Where | `virgen_del_cayo` | `piece_id` |

## Tone

A promise made at a small shrine, as people do: no doctrine, no prayer text, no joke. The words say only that a promise was made and that it was kept.

## Calls made without the owner (review after playing)

1. The study's row says "at a fire"; the brief says at the Virgencita. Built at the Virgencita, which appears on about half the islands from the second on, so the promise is found, not crafted.
2. The promise is a state of the player, not an item: it cannot be dropped, traded or lost at sea.
3. In co-op it fires at the end of the downed timer, not at 0 Salud, so it never takes the revive away from the team.
