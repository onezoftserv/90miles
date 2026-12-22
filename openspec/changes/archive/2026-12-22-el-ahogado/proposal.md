# Proposal

## Why

ISLANDS §8 puts a man on the shore below the freighter's camp: *El ahogado*, lashed to a raft frame, with *Las cartas de la Yuma* and Yunior's uncle's watch in his pocket. CHARACTERS §4 and ITEMS list him and the letters. The build has neither: the watch lies on the rock beside the hull with nobody near it, and the island where the most people were lost has no one on it who was.

## What Changes

- **The drowned man.** On every shipwreck reef he lies on the shore by the ship's bow, tied to what is left of his raft. A press asks what to do: cover him with stones (45 s, 20 Energía, +12 Ánimo to whoever stands by; the choice says what it costs), or take the packet and go (at once, −8 Ánimo to whoever stands by).
- **Las cartas de la Yuma.** Five short letters between a sister in Hialeah and the brother who never arrived, read in order, once each, from the bag.
- **The uncle's watch is on him**, for a party that travels with Yunior and has not found it yet. It no longer lies beside the hull.
- **A door in Hialeah.** Whoever lands afterwards reads one line in the credits about delivering the letters, and it knows which of the two they did.
- **Solo:** one player does all of it alone; nothing here is needed to leave the island.

## Capabilities

### Modified Capabilities

- `island-generation`: set pieces on a ship's shore; the drowned man; an effect's conditions in a set piece's choice.
- `npcs-dialogue`: *Las cartas de la Yuma*.
- `crafting-inventory`: where Yunior's uncle's watch lies.
- `endings-progression`: the door in Hialeah.
- `art-pass`: the drowned man drawn.

## Impact

Changed: `HullPlanData.shore_pieces`, `SetPieceSites.ashore`, `IslandLayout.is_free`, `SetPieceSite` (an effect's conditions), `FoundPages` (the flag of a thing given out), `found_pages.tres` (one row less), `hull_carguero.tres`, `hud_text.tres`. New: `set_pieces/el_ahogado.tres`, `npcs/el_ahogado.tres`, `dialogue/el_ahogado.tres`, `items/cartas_de_la_yuma.tres`, `scenes/art/ahogado_look.tscn`, the sheet `ahogado.png` and an icon, `test_el_ahogado*.gd`.

**Seeds.** No island's generation changes: where he lies is worked out from the island as built.
