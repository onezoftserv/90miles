# por-donde-anda: whose arrow is that

## Why
Seen with four real windows (2026-12-23): four friends land apart on the first island, and each screen shows three identical green arrows at its edges. With two players an arrow can only mean one person. With four, nobody can tell which one leads to the friend who has the water or asked for help, so people walk to the wrong one or have to ask.

## What Changes
- While two or more teammates are on the island besides you, the arrow of each one out of view says whose it is: the start of their name, in the colour of their square in the crew list.
- Where the name has no room, its first letter; where that has none either, the plain arrow as before.
- With one teammate the arrow stays plain. A downed teammate's arrow is as it was.

## Capabilities
### Modified Capabilities
- `ui-shell`: "Off-screen teammate pointers" gains names from three players up.

## Impact
`TeammatePointers` and its tuning. Drawing only, nothing is sent. Alone nothing is drawn, as before.
