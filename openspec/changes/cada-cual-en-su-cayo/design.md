# Design: cada-cual-en-su-cayo

## Context

`NpcKeeper` takes the first spawn rule that fits the island. A companion's first rule is its companion-lot rule (`CompanionLot.lot_rule`); a later rule stands it whenever it has stood nowhere else this run and fewer than three companions have. El Chino (`Rule_hideout`) and Alfredo (`Rule_lighthouse`) already work this way.

## Decisions

- **D1. A second rule, not a wider first one.** Adding the chains to the lot rule would leave the island the lot picked as the only one, so a party on another path would still meet nobody. A second rule leaves every reef cay as it was.
- **D2. No chance on the second rule**, as for El Chino and Alfredo: the design names one place for each of them, and the cap of three a run holds.
- **D3. Yusnavy stands on rock or cliff** by the colony, where the gulls are. The quarry look has no colony: with no anchor he stands on the nearest rock a few cells from the landing.
- **D4. Tomás stands beside the hull**, on dry ground, by the hull's anchor, so he moves with it when the hull changes.

## Reference games

- Shattered Pixel Dungeon, Brogue CE and DCSS were not read again for this change: it adds no mechanic, and reuses the placement `el-escondite` compared with them.
- Don't Starve Together: the same.
