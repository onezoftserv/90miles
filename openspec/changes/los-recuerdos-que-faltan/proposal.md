## Why

`docs/GAME_DESIGN.md` §14 and `docs/ITEMS.md` promise nine keepsakes and the game ships six. The piece of map, the signed baseball and the cassette were never listed as tasks, so nobody built them; the botija's "+5 with the cassette" waits on the last one.

## What Changes

- **Pedazo de mapa** (`pedazo_mapa`): opens by reaching the storm key. Once a run it shows one hidden route of the island the party is on.
- **Pelota firmada** (`pelota_firmada`): opens when Yusnavy reaches land. Thrown, it lifts everyone near by 10 Ánimo, once a day.
- **Casete de son** (`casete_son`): opens by landing as a Músico. It plays a son with no Músico, once a day, and counts as songs for the botija.
- The three unlock kinds that were data with no code (an island family reached, a landing with a background, a companion ashore) are counted.
- **Solo:** each is earned, carried and useful with exactly 1 player, offline. The map shows its route to the lone player, the ball and the tape lift the lone player.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `endings-progression`: MODIFIED "Keepsakes".
- `escape-routes`: ADDED "The piece of map".
- `survival-meters`: ADDED "A song on tape".
- `crafting-inventory`: MODIFIED "The botija"; ADDED "The signed baseball".

## Impact

Three item files and icons; `Recuerdos`, `RecuerdosKeeper`, `Perfil` keys, `IslandRoutes`, `Sabor`, `ConditionCheck`. No message is added: a found route, a song and a noise already reach every peer.
