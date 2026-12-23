# A raft with a name (la-balsa-con-nombre)

## Why

Every run banks a point per island reached, and the points buy five boosts for 15 points in all. In the twelve-run careers of the between-runs review (`docs/reviews/2026-12-22-between-runs-review.md`) the last boost was bought between runs 3 and 5, the bank filled its 12 and stayed full for good. From then on a run wins nothing on that page, and that is just when new islands and new people begin to run out too (`docs/v2/new-content.md`: about 8 of the first 20 runs bring nothing not met before). A player on their tenth run needs a small thing of their own to come back for, and one that does not make the sea any easier.

The raft is the hero of every run and has no name. In Cuba anything that moves has one painted on it.

## What Changes

- **Recuerdos has a page for the raft, "La balsa".** Once every boost is bought, points buy names for it from a handwritten list ("La Ya Casi": lleva veinte años llegando) and things to fly from its pole (a shopping bag, some boxers). What is bought is kept for good; one of each is on at a time, and both can be taken off. Until then the page can be read and says what opens it.
- **The name is on the run.** In the heading of the lobby, on the prompt that launches the raft, on the line when the raft is built, breaks and floats again, and on the summary beside the mile. A raft built after losing the first carries a number: "La Insumergible II".
- **What flies is on the raft**, ashore, at sea and in the lobby's picture: each player's own, on their own corner. The name is the host's.
- The summary says that points name the raft once the boosts are done, where it said nothing.

## Impact

- Specs: `endings-progression`, `ui-shell`, `art-pass`, `coop-networking`.
- Code: `la_balsa.gd`, `raft_shop.gd`, `raft_ware.gd`, `raft_ware_list.gd` and `raft_wares.tres` (new), `balsa_page`, `raft_preview.gd` and `raft_flags_look.gd` (new), `perfil.gd`, `perfil_merge.gd`, `puntos.gd`, `pinta.gd`, `recuerdos_screen`, `lobby_screen.gd`, `lobby_crew.gd`, `game_shell.gd`, `raft.gd`, `raft_fittings_look.gd`, `interactable.gd`, `crossing_hud.gd`, `note_label.gd`, `journey_strip.gd`, `run_summary.gd`, `summary_screen.gd`, `build_site.gd`, `coop_session.gd`, `finger_menus.gd`; art: `tools/art/raft_flags.py`.
- Nothing here makes a run easier or harder.
