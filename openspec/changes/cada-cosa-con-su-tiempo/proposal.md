## Why

In a drawn run (Spanish, two players, seed 3921) a fog had come in on the fifth island and nothing could be seen past six tiles. Then the notice said: "¡La lancha de la guardia echó el ancla! La tripulación se tiró al agua y Rodríguez se acostó en la proa a coger sol." Nobody sunbathes in a fog. A minute later it was a squall, and the players themselves said that in such rain the boat does not go out.

The American plane already waits for a sky it can see through. The drone does the same job on the far islands and did not: it came in fog, in a squall and in the middle of the hurricane, and asked to be waved at.

## What Changes

- The patrol boat stops for its swim only while the sun gets through. In fog, or under a norte that has closed the sky over, it goes by; if it clears before two in the afternoon, it stops then.
- The drone's moment waits while the weather would not let it fly (a squall, the hurricane) or see (fog), as the plane's does.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `island-generation`: "The patrol that stops" and "The drone over the far islands".

## Impact

`chapuzon.gd`, `drone_keeper.gd`, `avioneta_keeper.gd` (asks the same question through `WorldSky.clear_from_above`). No dice move: the pieces stand where they stood, only their moment waits.
