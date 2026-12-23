# con-el-mando-en-la-mano

## Why
The run played key by key (`lo-que-falta-por-decir`) was played again with a controller. Two faults were left:

- Somebody who starts on the keyboard and picks up a controller kept reading "[W][A][S][D]: caminar" on the page with the keys, the one page that says how to play.
- On the ground with a sábila in the bag, the slot shone as if it were the cure, the player said "Si no me curo ahora, de aquí no paso", and the use button answered "Eso no se usa así: mira su ficha". Twelve seconds are few to read a card, and only a drink gets anybody up.

## What Changes
- The page with the keys is written again when the device in the hand changes, with the time it had left.
- On the ground with nobody to help, the bag dims everything that would not stand the player up, marks no cure, and a refused use says that only a drink does.

## Capabilities
### Modified Capabilities
- `ui-shell`: the page with the keys follows the device.
- `inventory-hud`: the bag and its refusals on the ground.

## Impact
`libreta_card.gd`, `libreta_keeper.gd`, `inventory_strip.gd`, `hud_text.gd`, `hud_text.tres`. Drawing and words on each player's own screen; no rule of the game changes.
