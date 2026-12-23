## Why

After eight or ten runs the album of creatures, the endings and the keepsakes all have their page, but the journey itself has none. The game holds 18 cays (each chain and its variants) and 15 ways off them, and a run shows at most six of the first and five of the second. Nothing says that the lighthouse a player crossed twice also stands dark, that the mangrove was the other arm of a fork they never took, or that a cay they know has a boat they never built. A player who always leaves on the raft can believe they have seen the game.

The island a run opens on was also never counted as seen by the run summary, because it is built before the island keeper starts to tell anyone about new ones.

## What Changes

- The Recuerdos page gets a third side, "Lo visto": every cay of the journey and every way off one. What the player has seen has its name, what it is and how many times. What they have not reads "¿?", with the mile where a cay stands and words on where to look: the fork to choose at, the cay that has another face, the cay that has another way off.
- The run summary counts first times by variant, and says ways off too: "Otra manera de salir: la Vieja. Van 3 de 15."
- The closest thing to win may be a way off a cay the player has stood on, once they have reached island 3.
- The profile counts each cay by its variant from now on. A profile from before reads its family counts as the standard cay.
- The island a run opens on counts; a guest counts the host's, and not the one built while waiting for it.

## Impact

- Specs: `endings-progression`, `ui-shell`.
- Code: `lo_visto.gd`, `sight.gd`, `lo_visto_page.gd/.tscn` (new), `recuerdos_screen.gd/.tscn`, `recuerdos_keeper.gd`, `recuerdos.gd`, `run_prize.gd`, `perfil.gd`, `route_data.gd` (`untried_hint_es`, `untried_hint_en`); data: `chalupa.tres`. No difficulty number changes, and nothing here changes what a run deals.
