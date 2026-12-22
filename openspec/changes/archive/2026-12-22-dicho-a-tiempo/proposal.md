## Why

Island 1 was played twice from the title screen as somebody who had never seen the game. The player died of thirst while the character only said that something hurt; heat lines sent them to "the shade" when a palm gives none; nothing ever said that work is held, not tapped; the crafting list never named its keys; and the loudhailer and the libreta's card covered the very line that taught something.

## What Changes

- At zero thirst or hunger the character says that it is killing them, and says so in place of the health lines while it drains.
- Heat lines name a roof or a dip, and that a palm covers nothing.
- A tap on work that is held says "Mantén [E] apretá."
- A bird that takes food out of the bag is named, with what it took; both thefts of the play went unnoticed.
- A palm with no coconuts left says so before it is climbed.
- The crafting list names its keys on its last line, and a faster tool by its name ("Más rápido con: Fosforera").
- The loudhailer's window and the libreta's card keep clear of what the player is saying.
- The English name of El Recomendado fits the trade screen.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ui-shell`: spoken lines at zero, and nothing over the player's own words.
- `inventory-hud`: the tap that says to hold; the thief named; the bare palm; the list's keys and tool names.
- `survival-meters`: the refused siesta names a roof.

## Impact

`meter_voices.gd/.tres`, `hud_text.gd/.tres`, `interact_prompt.gd`, `inventory_strip.gd`, `craft_list.gd`, `run_hud.gd`, `libreta_card.gd`, `el_recomendado.tres`. Words and drawing only, and one message from the host to a robbed client; no rule or number changes.
