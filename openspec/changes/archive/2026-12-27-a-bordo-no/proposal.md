## Why

At sea the meters change their rules and nothing said so. Nobody rests, eats or drinks aboard. In the water strength goes in half a minute, and then drowning takes 10 Salud a second: the first the player heard of it was on the death screen. The strip lit up a cure that the sea refuses. A fall was only told to whoever had something in the hand to lose. And a raft in pieces offered a lone rider with no wood to float it again "con 2 maderas".

## What Changes

- **Drowning is named eight seconds early**, on the danger line, with what to do while there is something to climb. While it happens, it says so before anything else.
- **Every fall is said**, with what swimming costs, after the line of what the sea took if it took something, and the balsero has lines for the sea: no roof, no fire and no bed in them.
- **No cure is offered at sea**, neither by the strip nor by the balsero, whose lines about a wound, a low Salud or a low Ánimo there send nobody to what the sea has not. The rest key says that nobody sleeps at sea only while they are there (`lo-que-falta-por-decir`), not to whoever has landed and waits.
- **Before launching**, whoever is short of water or food and carries some reads to do it before they sail.
- **A broken raft tells a lone rider without the wood** how much they lack.
- The castaway and the netted turtle say who they are when they come in sight, so nobody passes the Ánimo they give without knowing.

No drain, harm or time changes.

## Impact

- Specs: `crossing`, `inventory-hud`, `survival-meters`, `ui-shell`.
- Code: `crossing.gd` (`strength_left_s`), `crossing_hud.gd`, `crossing_text`, `rest_keeper.gd`, `inventory_strip.gd`, `meter_voices.gd`, `interact_prompt.gd`, two encounters' sight lines.
