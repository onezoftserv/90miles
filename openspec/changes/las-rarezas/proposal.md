## Why

`docs/ITEMS.md` "Wreck loot and oddities" promises five things nobody could find: the GPS, the cigars, the pages to burn or read, the hand pump and the baseball. The freighter's log of `docs/CHARACTERS.md` had no text either.

## What Changes

- **GPS sin pila** (`gps`): beside a truck battery it gives one reading. The next crossing with a current is then held on course, as with a navigator aboard. One lies in El Loco's cave, which always has a battery, half the time.
- **Tabacos de caja** (`habanos`): by a fire, +15 Ánimo each, and a puff the patrol boat sees by the same rule as a fire's smoke. The freighter and the tour boat.
- **Periódico viejo** (`periodico`): ten sheets that each light a fire, or are read (+5 Ánimo the first time, four official pages). The freighter and the keeper's house.
- **Bomba de achique** (`bomba_achique`): carried by someone aboard, leaks drain half as fast and the squall takes 30% less. The freighter and the stranded skiff.
- **La bitácora del carguero** (`diario_capitan`): the captain's log, four entries, by the hull.
- **Solo:** each works for one offline player: one rider aboard is enough for the reading and the pump.
- The baseball is a change of its own: throwing it needs a new kind of attack.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `content-data`: ADDED "Power nearby".
- `crossing`: ADDED "The GPS holds one crossing", "The hand pump".
- `crafting-inventory`: ADDED "Wreck oddities".

## Impact

Item and place data, one condition kind, the crossing's leak, squall and drift sums, the patrol's smoke check. Finds are `laid_last` with their own dice, so no other find moves; islands that roll one get a new hash.
