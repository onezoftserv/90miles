# que-le-falta

## Why
Every item of the game was used at the wrong moment, and every kind of thing on eight islands was pressed with empty hands. Five items (sugar, salt, the fuel drum, the spool of nylon and the sail board) answered only "Ahora no se puede.", which leaves the player to guess: the sugar waits for a cup of rainwater, the board for the breeze. The soaked manual answered nothing at all: a press on it, twice, changed nothing on the screen, and a page picked up vanished without a word about what it was or how many were left.

The ways off the islands were then taken one by one. The binoculars' key read "Otear" and one tap on it left the island for good, swimming, with the raft half built; the sail board's read "Prender", as a lamp's does. And leaving with the dolphins near El Viejo took his health bar and his music across the whole sea, over the crossing's own bar.

## What Changes
- A use that waits for something else in the bag names it; one that waits for a weather names the weather.
- A look at the soaked manual says what it is and how many pages it lacks. Each page found says how many are left, and the last one where the covers are.
- A use that leaves the island says so on the bag line and is a hold of 1.5 s.
- A boss's bar and music end when the player leaves its island.

## Capabilities
### Modified Capabilities
- `inventory-hud`: a use that waits for something names it, and one that leaves the island says so.
- `escape-routes`: the binoculars' use reads "Irse a nado".
- `ui-shell`: a boss stays behind with its island.
- `island-generation`: the soaked manual talks.

## Impact
`missing_for_use.gd` (new), `inventory_strip.gd`, `manual_puzzle.gd`, `boss_bar.gd`, `hud_text.gd`, `hud_text.tres`, `binoculars.tres`, `tabla_vela.tres`. What an item needs and what the manual teaches do not change.
