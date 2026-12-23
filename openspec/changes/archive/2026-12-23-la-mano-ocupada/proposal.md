## Why

A review of the HUD's panels found two ways a press in a window also acts on the world:

- The trade panel, or any window a talk opens as it ends, loses the interact button a frame later, so a press that chooses a row also picks up what lies at the player's feet.
- Solo and on the host, the talk that answers a choice opens with the HUD thinking nothing is open: the prompt, the use and the give buttons work under it.

Both are one fault: the windows shared one flag for interact and one for the HUD's input, and any window that closed cleared them for all.

## What Changes

- **Each window holds and releases its own claim** on the interact press (`PlayerBody.hold_interact`, `release_interact`).
- **The HUD's input stays held** while any window it follows is open (`RunHud.follow_list`).
- **Solo:** the same for one player offline. Co-op: all of it is local to each peer; nothing sent changes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `inventory-hud`: "Screens take input first".

## Impact

- `scenes/player/player.gd`, `scenes/npc/{hold_panel,npc_talk_panel}.gd`, `scenes/ui/{run_hud,craft_list,sign_note}.gd`, `scripts/npc/{npc_keeper,trade_keeper,npc_choices,domino_keeper,leccion_role}.gd`.
- Tests: `tests/unit/test_la_mano_ocupada.gd`.
