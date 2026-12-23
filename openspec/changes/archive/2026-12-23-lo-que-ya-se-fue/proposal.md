## Why

On the storm key the hurricane takes the family's boat when nobody has tied it. "The hurricane took the family's boat", says the notice, and half a minute later, walking out of the house, another one said: "The family's boat is moored off the house. Help tie it down before the hurricane, and afterwards Rosita's husband will take you off the cay." The spot where it had been still counted as seeing it. The same happened with any carrier that had left, somebody who knows every way off would name it, and the libreta kept sending the player to a boat that was no longer there.

## What Changes

- A way off whose carrier has left the island for good is no longer found, named or shown on the map, and the libreta strikes it off, whether it was found before or not.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `escape-routes`: one more requirement.
- `libreta`: "The libreta says how to leave".

## Impact

`island_routes.gd` (one question, `has_gone`, asked where a way is found or told), `way_out.gd`. Nothing that could be ridden changes: a carrier that has left already took nobody.
