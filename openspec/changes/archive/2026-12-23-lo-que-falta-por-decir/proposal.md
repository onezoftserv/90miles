# lo-que-falta-por-decir

## Why
A whole run played by hand on 2026-12-23, every key pressed twice and every job stopped halfway, with a look at the picture each time. The owner runs into exactly these: something happens, or refuses to, and nothing on the screen says so.

- A tap on a paddle, a rope or a brace did nothing and said nothing, because those holds show no ring.
- Pressing the rest key at sea said it was not the hour.
- The raft landed with thirty points less and nothing said it.
- What fell overboard had no name: "Lo tuyo flota".
- A coconut takes six seconds to open and drink, and only the wait told.
- The trade window never said how to offer something else.
- A swimmer who went up or down the sea ended under the bars or under the bag, out of their own sight.
- On the ground with seconds left, and swimming for their life, the libreta's pages went on covering the middle of the screen, and the bag offered to hit.

## What Changes
- Work that lasts while the button is held and shows no ring says to hold it when it is only tapped.
- The rest key at sea says why nobody sleeps there.
- After a landing that wore the raft, the notice row says how much, once.
- The lines of a thing in the sea end with its name.
- A use of 4 seconds or more says its seconds on the item's line.
- The trade window says how to offer something else, and drops an old answer when another thing is held.
- A rider keeps to the part of the crossing's sea that the HUD leaves in sight; what they lost floats there too.
- The libreta's page waits while the viewer is on the ground or swims on a crossing; a weapon does not offer to hit on the ground.

## Capabilities
### Modified Capabilities
- `crossing`: the sea a rider keeps to, the names of things adrift.
- `inventory-hud`: seconds of a long use, no blow offered on the ground.
- `ui-shell`: taps on work with no ring, the landing's wear, rest at sea, pages that wait.
- `npcs-dialogue`: the trade window's own hint.

## Impact
`crossing.gd`, `crossing_overboard.gd`, `crossing_hud.gd`, `interact_prompt.gd`, `inventory_strip.gd`, `run_hud.gd`, `libreta_card.gd`, `landing_wear.gd` (new), `trade_panel.gd`, `rest_keeper.gd`, `hud_text.tres`. No number of the game's difficulty changes; the swimmer's sea is shorter by the strips under the HUD.
