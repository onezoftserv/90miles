## Why

A review of a beginner's first runs (2026-12-23, findings F1, F4, F7, F13, F14, F16, F19, F21, F24, F27, F28 and F32) found many small places where the game knows something and does not say it. The only page with the keys leaves with the first sign the player reads. No line names the key that hits. A tap on the item card's button flashes it for a tenth of a second. Four windows are chosen in with the arrows and never say so. A hold of 12 s looks like one of half a second. At sea the paddles say west and east while the calls say left and right.

## What Changes

- "Cómo se juega" stays its whole reading time, and waits under a sign's note, a window, the run menu, the map or a danger. A press of E on something leaves any page of the libreta alone.
- A key has one name in a run and on the controls page: "Mayús", "Espacio".
- The key that hits is on that page and on the item line of a weapon in hand: "Machete · [Espacio] Pegar · [G] Soltar".
- A tap on V keeps the item card open until V again, a key that acts, a step or two away or a danger. Holding works as before.
- A talk's choices, a trade, a set piece and a raft's locker begin their foot with "[↑/↓] Mover". The trader's answer ends before the pictures, and the line of a wary trader is right for one person and for a group.
- A hold of 4 s or more says its seconds before it starts ("Armar Fogatica (12 s)"), fishing and the pot too, which also get the ring they lacked, and the crafting list says how long the work takes ("Toma 20 s").
- The paddles say left and right. The first calls for a rock, debris, a fin and La Jefa say where to go and what to do there.
- "Guardar y salir" at sea adds "En tierra sí.", the English chip of the item card reads "[V] Info", and forced visions say what they do instead of "Ánimo: Visiones".

## Impact

- Specs: `libreta`, `inventory-hud`, `npcs-dialogue`, `crossing`, `ui-shell`.
- Code: `libreta_card.gd`, `libreta_keeper.gd`, `run_hud.gd`, `interact_prompt.gd`, `inventory_strip.gd`, `hold_panel.gd` and its four windows, `craft_list.gd`, `crafter.gd` (one question), `input_labels.gd`, `controls_card.gd`; texts in `hud_text.tres`, `crossing_text.tres`, `item_card_tuning.tres` and the menus. Nothing on the host changes and nothing new is sent.
