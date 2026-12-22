## Why

Two warnings the HUD owes the player have been open since `cuenta-regresiva` and `island-pressure`. A bleeding or poisoned player sees time left, not what it costs: they cannot tell whether the wound can wait. And a party that spends the night building launches with no energy, and finds out in the water.

## What Changes

- The Salud bar darkens the last part of its fill: the health that what is on the body will still take.
- A launch prompt warns a player with too little energy to survive a fall.
- "Daytime sight on the open beach", the other half of the same follow-up, is closed without building it (design D4).
- **Solo:** both are worked out for the one player, offline, with nothing sent.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `survival-meters`: ADDED "The health still to be lost".
- `inventory-hud`: ADDED "The launch's strength warning".

## Impact

`SurvivalMeters.health_owed` (one synced number), `MeterBar`, `MetersHud`, `InteractPrompt`, two tuning numbers.
