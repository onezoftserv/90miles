# Proposal: las-gaviotas

## Why

`docs/ISLANDS.md` §6 lists the lighthouse key's old garden as "Noni, aloe, a mango tree (food 20, thirst 10), grapefruit | Gulls". `el-faro` built the garden (two mangoes that grow back each dawn, two sea grapes, an aloe) and left the gulls out, because the seagull nests only in nest palms and the generator writes none on a generated island. The key's "Not yet" line and `TASKS.md` still list "the gulls". As built, the lighthouse has an unlimited well and nothing that competes for its food, so its garden is a free daily meal.

## What Changes

- **Two gulls nest by the garden.** A new row at the end of the creature posts table (`creature_posts.tres`) stands two seagulls on every lighthouse key, standard or dark. Each stands within 3 tiles of the old garden, on scrub, beach, dune or rock, clear of the garden's fruit and of each other, with its nest where it stands. Appended last, the row moves no other island's posts.
- **They go for the garden's fruit.** They keep the seagull's ways unchanged:
  - By day they swoop on food lying within 8 tiles of the nest: the two mangoes that grow back at dawn, the two sea grapes, and anything the party leaves there.
  - They also swoop on the food a player on land holds in hand.
  - They take one item each, eat it, and come back 30 s later.
  - They leave packed food and the aloe alone, rest at night and never hurt anyone.
  - A player within 2 tiles shoos one for 30 s.
- **What it costs.** To eat the garden's mangoes, the party must get there first, shoo the pair, or be in the garden at first light. The doc gives the lighthouse "Few" threats, and the gulls are a nuisance, not a danger.
- **Run bot.** The bot already eats out of sight of a nest palm. It now also eats out of sight of a gull posted by a POI. It does not shoo or keep watch, so the bands measure the price for a player who does not guard the garden.
- **Words.** The seagull's album description and `docs/BESTIARY.md` say they also nest by the lighthouse's garden.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `creatures-ai`: ADDED "Gulls in the lighthouse garden": two seagulls stand by the old garden on every lighthouse key. They take its fruit by the seagull's own rules, and no other island's posts move.

## Impact

- Data: `game/resources/creature_posts.tres` (one row, appended), `game/resources/creatures/seagull.tres` (its description).
- Run bot: `tests/helpers/run_bot.gd` (`_gull_safe` counts posted gulls' nests).
- Tests:
  - New: `test_las_gaviotas.gd` (the row and its posts over seeds; nothing elsewhere moves), `test_las_gaviotas_solo.gd` (one offline player through the shell: the pair at the garden, a mango taken by day and not at night, a shoo) and `test_las_gaviotas_net.gd` (a client sees the pair and the taken mango gone).
  - Updated: the tests that pin the end of the posts table, each with a dated comment.
- Docs: `docs/ISLANDS.md` (the lighthouse's "Built as" and "Not yet"), `docs/BESTIARY.md`, `TASKS.md`.
- No code in the game's scripts, no new creature, no new autoload, nothing in `backend/`.
