## Context

Four scripts wrote `PlayerBody.hud_holds_interact` and nine windows wrote `RunHud.list_open`, each a plain bool, so the last writer won.

## Decisions

- **D1. Claims by window.** Both flags are true while any window's instance id is held. Rejected: each open window setting the flag again every frame, which depends on the order the windows run in, leaves a physics tick open and does nothing for `list_open`.
- **D2. A freed window holds nothing.** An interact claim by a freed window no longer counts.
- **D3. The choice panel is left as it is.** With D1 it no longer matters that it asks before it closes.

## References

- None: this only restores rules already decided (inventory-hud "Screens take input first", npcs-dialogue "Talking to a standing NPC"), so no reference game was studied.
