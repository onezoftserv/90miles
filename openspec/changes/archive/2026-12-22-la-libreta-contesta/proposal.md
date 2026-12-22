## Why

A newcomer who gets stuck opens the libreta (Esc, "Libreta") and finds a promise, forty-four rows reading "To'avía no lo has visto" and a line of miles. It answers none of the three things a stuck player asks: what the raft still takes, what else gets them off this island, what an item does. The last one has its card ([V]). The hint of a way off is worded for every route, but it shows once in the notice row and is gone.

## What Changes

- Ashore, the page opens with "Pa' salir de aquí": the raft's whole bill as have/need, counting what is laid down and what the player carries; then the hint of each way off found on this island, kept from the moment it was found; and, while another waits, a line that says to look, read the signs and ask.
- Once nothing is missing for the raft, that line is the objective row's (work it, wait for the dark, launch).
- A friend who joins gets the hints already found, with no notice.
- The album lists the kinds met and says how many are left in one line.

## Impact

- Specs: `libreta`.
- Code: `way_out.gd` (new, reads only), `island_routes.gd` (`told`, `receive_told`), `libreta_page.gd`, `run_hud.gd`, `hud_text.tres`.
