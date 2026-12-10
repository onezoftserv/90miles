# Proposal: animo-auras

## Why

Ánimo moves for two reasons only, and both are written in code: a teammate within 5 tiles restores it and a lit fire within 5 tiles stops the night's drain. Nothing in the world can say "this place is good for you" or "this place weighs on you", so where a party camps does not matter. The project's DST study (the engagement review's "Ánimo auras" row; `docs/REFERENCE_DST.md`, "Sanity") names this as the cheapest way to make the morale meter about the world.

## What Changes

- **An aura is a row of data.** `game/resources/animo_auras.tres` lists every aura: an id, Ánimo per second, a radius in tiles, and whether it keeps a player company at night. A creature (`CreatureData.animo_aura_id`), a structure's recipe (`RecipeData.animo_aura_id`) or a set piece (`SetPieceData.animo_aura_id`) names a row. Adding an aura to a crab is a content edit.
- **Company and fire are two of the rows**, with the numbers they always had: `company` (+2 a minute within 5 tiles, keeps company) and `fire` (0, 5 tiles, keeps company). Both fire recipes name `fire`. Every existing survival test passes unchanged.
- **Two places to find.** The first two files in `game/resources/set_pieces/`: *La Virgencita del cayo* (a niche of stones with a small plaster figure; +6 a minute within 4 tiles, and you are not alone beside her at night) and *La balsa rota* (a wrecked raft with an empty life vest; -6 a minute within 4 tiles). An island from the second on stands at most one, on a free sand cell worked out from the layout alone, so every peer has the same place with nothing sent. Looking at one opens its text as a sign note.
- **A creature that wears on you.** The shore soldier names `miedo` (-6 a minute within 5 tiles): being searched for costs nerve as well as time.
- **The cue is the one the HUD has.** The rates of the two places are above the Ánimo row's trend threshold, so the row's arrow points up beside the Virgencita and down beside the wreck. No new HUD element.

## Solo

Everything here is the same with exactly 1 player, offline: the places stand from the layout, the host's meters read them, and the shrine is the one thing besides a fire that holds off a lone player's night. Nothing needs a teammate. `test_animo_auras.gd` runs with 1 player.

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| company | +0.0333/s, 5 tiles, keeps company | `animo_auras.tres` |
| fire | 0, 5 tiles, keeps company | `animo_auras.tres` |
| virgen | +0.1/s, 4 tiles, keeps company | `animo_auras.tres` |
| balsa_rota | -0.1/s, 4 tiles | `animo_auras.tres` |
| cruz | +0.0333/s, 3 tiles, keeps company | `animo_auras.tres` (used by `luto`, `la-cruz`) |
| miedo | -0.1/s, 5 tiles | `animo_auras.tres` |
| A place per island | from island 2, chance 0.5, equal weights | `set_pieces/*.tres` |
| Place clearances | 6 tiles of walking from the landing, 2 tiles clear | `animo_auras.tres` |

## Calls made without the owner

1. The Virgencita is a plaster figure in a niche, not a named image of any real shrine, and her text makes no joke.
2. Auras of the same id count once (three teammates are one company, as today); different ids add.
3. `SetPieceData.once_per_run` is not honoured yet for these two (the pick is per island from the layout, with no run memory, so that clients need nothing sent); both files say `once_per_run = false`.
4. A handmade island always rolls the same place (the coast cay at island 2 always has the Virgencita); a generated reef's changes with its rows.
