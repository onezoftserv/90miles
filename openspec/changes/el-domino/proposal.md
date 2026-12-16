## Why

`docs/ISLANDS.md` lists "The dominoes night" as set piece 12 ("Any camp, 2+ players": "Dominoes found; a full night of play restores morale to 100 for all, costs the night, crabs eat everything unsealed"), and `docs/ITEMS.md` lists the dominoes among the oddities ("Nobody leaves mid-game"). No island lays a box and no item plays a game. The rest system already runs the night faster while the party sleeps and wakes it on threats, hits, thirst and a dead fire; this change adds a table to it as a third way to spend the night, so a party can trade a night's sleep and the food it left out for Ánimo.

## What Changes

- **The item** (`items/dominoes.tres`, "Dominó"): an oddity (weight 1) that is never spent, with one use, *Jugar* (a new use action `DEAL`, 2 s): only at night, with a lit fire within 2 tiles. On the host the use asks the island's game to seat the table and does nothing else. Refused by day in its own words («El dominó es pa' la noche, al lado de la candela.»). Hand-drawn icon.
- **The set piece** (`set_pieces/dominoes_night.tres`, "La noche del dominó"): from island 2, never on the last island or off the graph, on one stay in five (its own dice, never at run seed 0), once a run. The host lays the box as an ordinary pick-up on dry land 2 to 4 steps from the raft's build site (where the party makes camp), and sets the run flag `set_piece:dominoes_night:laid`. Anyone picks it up and carries it on.
- **The deal** (keeper `DominoNight`, a session child on every peer): when the use completes, the host seats a table round the dealer: every other player within 3 tiles who is awake, standing still, on land, not thirsting, and able to act, nearest first, up to four at the table. With no player beside them, the nearest companion within 3 tiles who is alive, not frightened and not fled takes the seat (the solo alternative). Refusals, each told to the dealer in its own line: a game already at the table, the dealer in the water, a threat under way, an empty thirst, nobody to play with.
- **The table** (`RestKeeper`, a fourth state `DOMINO`): seated players stand still at the table, and they count as asleep for the faster night (a party all asleep or at the table runs the night 6 times faster). Nobody leaves mid-game: when anyone at the table moves or presses a key, is hit, runs out of thirst, loses the lit fire within 5 tiles, or a threat comes (a raid warned, a squad out), the game is over for the whole table, and each reads why. A companion who took the seat breaks it too by dying, being frightened, fleeing or straying more than 5 tiles from where it was dealt.
- **Dawn**: the game ends. A game that ran at least the full night (150 s of the night clock, as a full night's sleep) gives everyone at the table Ánimo to its ceiling (100 unless they carry a luto), and nobody at the table gets the night's sleep energy, even one who slept enough of it before sitting down. A shorter game gives nothing.
- **The crabs' feast**: at the dawn after a full game, every loose food pick-up and every food stack on an open bundle (a jaba spread open, a cooler with its lid up) within 12 tiles of where the game was dealt is gone; sealed bundles, closed coolers, the raft's locker and what anyone carries are not touched. Every player on the island reads it («Mientras ustedes jugaban, los cangrejos se dieron banquete con to' lo que quedó destapa'o.»), or reads that the crabs found nothing when nothing was out.
- **Every peer** draws the table: the rest states carry `DOMINO` (a joiner gets them with the rest's join send), a mark over each seated body, and on a seated player's own screen «Jugando dominó…», the party count in co-op and how to get up; the screen is not darkened. The feast line reaches every player on the island.
- **Solo:** a lone player plays with a companion beside them and gets the same night, the same reward and the same feast. Without a companion the box is carried until one joins.
- **The run bot** is not taught the game: it never deals, and it never picks the box up (it fetches only what its meters and the raft ask for). The bands are measured with the piece rolling as shipped.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "The dominoes night".
- `survival-meters`: ADDED "A night at the dominoes table".
- `weather-daynight`: MODIFIED "The night goes faster while the party sleeps" (players at the table count as asleep).
- `crafting-inventory`: ADDED "Dealing the dominoes".
- `coop-networking`: ADDED "The dominoes table on every peer".
- `art-pass`: ADDED "The dominoes' icon".

## Impact

- **Code:**
  - new `scripts/world/domino_night.gd` (the keeper: the roll, the box, the deal, the companion seat, the reward and the feast, the feast line on every peer) and `scripts/world/domino_tuning.gd`;
  - `scripts/world/rest_keeper.gd`: state `DOMINO`, `sit_at_table`, `break_table`, the table's waking rules, its dawn (`table_ended` signal), its count, mark and overlay lines;
  - `scripts/components/rest_tuning.gd` and `resources/rest_tuning.tres`: the table's mark;
  - `scenes/player/player.gd`: `REST_TABLE` (the state by value);
  - `scripts/data/item_use_data.gd`: `UseAction.DEAL`; `scripts/crafting/item_user.gd`: a DEAL use emits `CoopSession.dealt` and spends nothing; `scenes/net/coop_session.gd`: the `dealt` signal;
  - `scenes/ui/inventory_strip.gd`: the day refusal's words;
  - `scenes/structures/jaba_abierta.gd`: joins the group `open_bundles` (the feast finds them);
  - `scenes/levels/sandbar_island.gd` furnishes the keeper.
- **Data:** `resources/items/dominoes.tres`, `resources/set_pieces/dominoes_night.tres`, `resources/domino_tuning.tres`, lines in `resources/hud_text.tres` (rest notes, overlay lines, the use verb, the refusal, the feast).
- **Art:** `assets/art/items/dominoes.png` (hand source `tools/art/fixes/items/dominoes.png`, recipe `tools/art/item_icons.json`, 141 icons), its licence blocks.
- **Tests:** `tests/unit/test_el_domino.gd`, `test_el_domino_solo.gd`, `test_el_domino_net.gd`; counts in the art and content tests.
- **Docs:** `docs/ISLANDS.md` (row 12 and its bullet), `docs/ITEMS.md` (the dominoes' row), `docs/CONTENT_MANIFEST.md`, `TASKS.md`.
- **Nothing else moves:** the box is laid by the host on its own dice after the island's pick-ups; no other roll or position on the island changes. The run bot's runs change only by the box lying unpicked.
