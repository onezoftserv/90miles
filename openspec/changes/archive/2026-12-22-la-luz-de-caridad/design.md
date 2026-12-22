## Context

- A variant is a layer on its chain. `ChainVariants.variant_id(layout)` is read from the island text, so every peer knows it with nothing sent.
- `FoundPages` lays found texts by a point of interest on the host after the island loads. `Generator` is any fuelled light: the buoy's lamp already takes a jug in hand, shares its cell with a sign and cannot be stopped.
- `caridad_lamp` and `caridad_carta` drive Caridad's credits lines, which say what she does the morning after. `EndingScene` reads run flags only, never an inventory.
- Alfredo's second spawn rule stands him at the keeper's house whenever the party has not met him, on either look.

## Goals / Non-Goals

**Goals:** the dark house says who lived there; the beam and the letter can still be won; no line claims she is alive.

**Non-Goals:** a second quest chain, a grave on the island, bot rules, new balance numbers for the standard lighthouse.

## Decisions

### D1. New flags, not hers
`faro_prendido` and `caridad_carta_hallada`. Reusing `caridad_lamp` would play "Caridad put out the lamp at first light" for a dead woman. The beam reads either lamp flag. Rejected: conditions on every old line (eight edits, and each later line would have to remember it).

### D2. The same letter item
Rodríguez's favour asks for `carta_de_caridad`, and its description fits both. What differs is how it came, so the item's pick-up sets the found flag unless she gave it (`caridad_carta`). A given letter that is put down and picked up again stays given. This needed pick-up effects to respect their own conditions whatever their kind; until now only statuses did. The two shipped items with pick-up effects behave as before.

### D3. The lamp is the tower's generator, on that variant only
`PoiData.generator` with a new `variant_id`, stood by `PoiFittings` only there. The buoy lamp's rule (offered only with the jug in hand) leaves the climb to everyone else. Rejected: a second POI for the lamp (it would move the island's placement and its hash) and generators listed on the variant (a second place to look for a POI's fitting).

### D4. One jug, five days
Caridad asks two drums but lays both in the shallows. Nobody lays any here, so the price is one jug from the party's own fuel. A wick lamp burns less than a motor: 900 s a use makes a full jug five days, which covers the two islands left. The flag is set as it is lit, by day or night: its reader is a crossing days later, not someone watching that night.

### D5. The list tells the player what to do
Its last page names the lamp, the jug and the letter. The rest is who she was: the first raft she missed in 1991, the forty-one of August 1994, the names she crosses out. She writes standard Spanish, as she speaks. +10 Ánimo on a first read, like the other found texts.

### D6. The list and the letter are found pages
Two rows with a new `variant_id`, last in the table, so no other page's cell moves. Rejected: `loot` on the house (the island text would change on the standard too).

### D7. Alfredo greets, and that is all
A `greet` variant with the new condition `CHAIN_VARIANT_IS`. He is a doctor, went to Octavio's funeral (`la-farera`), and knows what the letter is. No new spawn rule: he already stands there.

### D8. The captain's cap
One line for the carrier and one for Rodríguez, between his question ("does she still correct everybody's spelling?") and his answer. His question stays: he does not know.

## References

The reference clones are not in this container; the entries come from notes in earlier archived changes and `docs/REFERENCE_DST.md`, not a fresh reading.

- **Don't Starve Together**, set pieces (noted in `el-faro-apagado`): scenes of a failed survivor tell what happened by what lies there, and are never traps. Borrowed: the list, the letter and the lamp are all help. "Pearl" (noted in `la-farera`): a favour ladder that could end with the light lit. Borrowed for the beam as its payoff. "Deck Illuminator" (noted in `el-canal-68`): a lamp fed fuel that burns down. Borrowed.
- **Shattered Pixel Dungeon**, `journal/Document.java` (noted in `el-diario-y-el-sobre`): pages of one document read in order. Borrowed. Rejected: pages spread over several floors; ours is one book.
- **Brogue CE** (noted in `el-canal-68`): help earned early pays off later in the run. Borrowed: the jug spent here is a calmer Stream two islands on.
- **DCSS** `item-use.cc` `read()` (noted in `el-diario-y-el-sobre`): reading spends the scroll. Rejected: the list is kept.

## Risks / Trade-offs

- [The beam costs one jug here and two on the standard key] → those two are laid for the asking; this one is not, and the island has no water until its well is mended.
- [The lamp gives the party's place away at night] → as the buoy's does (16 tiles), and only to a patrol in sight.
- [A party captured back to the island gets the list and letter laid again] → as every found page; a second letter does nothing.
