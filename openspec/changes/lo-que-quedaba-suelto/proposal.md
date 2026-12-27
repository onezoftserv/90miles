## Why

A candidate for v1 was gone through on 2026-12-23 as a stranger would, with every sentence of its page held against it. Seventeen sentences of the page, the guide and the ten answers did not hold and are corrected here. The rest were the game's own, small enough to have been there for weeks (others found the same day were already being mended in `palabra-de-balsero` and `ultima-vuelta`):

- **The arrows leave the row.** In Ajustes, right from "Sonido" went up to the box "Sin malas palabras" and not to "Contar un fallo" beside it. Looking for more of the same found the "Sonido" window, where nobody could go from a volume's "+" back to its "-", and "Cambiar teclas", where right from "Mayús" went to "Espacio", four rows below. It is so with the keyboard and with a gamepad.
- **The report forgets.** Whoever plays, closes the game with its menus, reads on the page where to tell what broke and opens it again got a text with no run in it: only a session that crashed was kept.
- **Gone on the doorstep.** The hut on the first cay, and the garden stall, are drawn over whoever stands past their foot, but they opened round them only from the eighth pixel on. Whoever stopped on the doorstep, the first door a new player walks up to, vanished.
- **The libreta stays behind.** Left and right go to the notes at the foot of the page, but the page did not go along: nothing looked chosen, and Enter ticked a note nobody saw.
- **A cut tail.** The summary's list ended with its last row, and the tail of a "g" hangs a pixel under it: "escogió" read as "escoqió".
- **Nobody says that a body mends.** Whoever is fed and watered gets health back by themselves (`bien-comio-y-dormio`), and at half health their character spoke only of aloe.
- **"Copiada" too long.** In the host's lobby the button said so after the other invitation, the one for another house, had been copied over it.

## What Changes

- Left and right stay in the row in those three windows, and in "Cambiar teclas" up and down stay in the column. One test walks every row of the menus.
- With no run in the session under way, the text also holds the last session that had one, under "LA ÚLTIMA VEZ QUE JUGASTE", with that run on top.
- A tall picture opens round a person as soon as they are past its foot. What lies on the ground keeps its seven pixels.
- The libreta scrolls to the note that is lit, and the summary's list has a pixel under its last row.
- Coming back from "Desde otra casa" the lobby offers its own invitation again.
- One of the lines at half health says that food, water and dry land close a wound, slowly.
- One English line said "tick" where the rest of the game says "check".

## Impact

- Specs: `ui-shell`, `art-pass`.
- Code: `settings_screen.tscn`, `sound_screen.gd`, `keys_screen.gd`, `fault_report.gd`, `lobby_screen.gd`, `see_through.gd`, `libreta_page.tscn`, `summary_screen.tscn` and its script, `meter_voices.tres`, two menu strings.
