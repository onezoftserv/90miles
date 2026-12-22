## Why

`docs/ISLANDS.md` (Variant B of the lighthouse) says that on the dark lighthouse Caridad has died this run and "her list, her lamp and a letter remain; Alfredo may be there instead". `el-faro-apagado` built the empty house and the broken well and left the rest to a later change. Today about one lighthouse in four is an island with somebody missing and nothing that says who she was, and the party loses the beam and the letter with no way to win either.

## What Changes

- **Her list.** *La lista de Caridad*, a found text of four pages in her own formal Spanish, lies by the keeper's house of the dark lighthouse. Its last page says the lamp in the tower is clean and takes one jug.
- **Her letter.** The sealed letter to Octavio lies there too. It is the same item she gives when alive, so Rodríguez still knows the hand and lets the party go once. A run flag, `caridad_carta_hallada`, tells a found letter from a given one: the carrier answers him that the house was dark, and he takes off his cap.
- **Her lamp.** With a fuel jug in hand, a player at the foot of the dark lighthouse's tower lights the lamp themself: a 6 s hold, one jug, five days of light. It sets `faro_prendido`, and the last crossing has the beam that halves the Gulf Stream, as Caridad's own lamp gives.
- **Alfredo.** He already stands at the keeper's house on both looks. On the dark one he greets with what he found: he came too late, and buried her facing north.
- **The endings.** Two credits lines for the lamp nobody tends and two for the found letter (a landing's and *Devuelto*'s). None of the lines written for her alive shows.
- **Solo:** one player finds, reads, lights and carries all of it alone.

Out of scope: her medal and her lesson, which need her; the names on the wall (*La lista* of `docs/CHARACTERS.md` is AI text, v2); any run-bot rule.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: MODIFIED "What a chain variant changes"; ADDED "The dark lighthouse's lamp".
- `crafting-inventory`: ADDED "A found page of a chain variant", "Pick-up effects with conditions".
- `content-data`: ADDED "The chain variant condition", "A generator's start flag and variant".
- `npcs-dialogue`: ADDED "Caridad's list", "Alfredo at the dark house", "The found letter and the captain".
- `crossing`: ADDED "The unkept lamp's beam".
- `endings-progression`: ADDED "The dark lighthouse in the ending".

## Impact

- **Code:** `condition_data.gd`, `condition_check.gd`, `island_travel.gd`, `found_page.gd`, `found_pages.gd`, `generator_data.gd`, `generator.gd`, `poi_fittings.gd`, `sandbar_island.gd`, `estrecho_tuning.gd`, `world_item.gd`.
- **Data:** `items/lista_de_caridad.tres` and its icon, `items/carta_de_caridad.tres`, `found_pages.tres`, `pois/lighthouse_tower.tres`, `npcs/caridad.tres`, the talks of Caridad, Alfredo and *La captura*, `estrecho_tuning.tres`, `hud_text.tres`.
- **Tests:** `test_la_luz_de_caridad.gd`, `_solo.gd` (1 player, offline), `_net.gd` (host and client); a case in `test_el_trato_solo.gd`.
- **Balance:** the island's text, dice and walk bands do not move. A party on a dark lighthouse can now buy the beam for one jug (Caridad asks two, but lays them).
