# Proposal: cual-es-cual-de-vuelta

## Why
`cual-es-cual` gave each friend a place, a colour and hair of their own, and names where the clothes do not help. Two more readers went through it after it was merged, and through a second evening with the same friends, and found where that did not hold:

- **The place was kept only for some.** A friend who joined a run already begun was not remembered, nor was anybody when the host closed the window instead of leaving by the menu. A friend of another evening could be given the place of one who had only stepped out for a moment. After "Otra vez" the new lobby had forgotten who left at the summary.
- **Names were missing where they are needed most.** At sea, with three friends in the water, only the raft's own names showed. Whoever watched a friend in the fog, or waited on the next shore for a crossing by night, was answered by what their own body sees and not by what is on their screen.
- **The dealt hair was not everywhere.** A friend dealt another hair in the lobby still had their own in "Tu oficio" and in "Recuerdos", and a host who went on alone with a kept trip kept the hair they had been dealt because of somebody who was not there.
- **Aboard.** Whoever came aboard at sea stood on top of a friend, and the companions were hidden behind a full raft.

## What Changes
- A friend's place is kept from the moment they are in a run, also when they come in late, and also when the game is closed by its window. Whoever is of this party goes before the friends of other evenings, through "Otra vez" too.
- The name over a swimmer shows at sea as on the island, and the dark and the fog are those of the screen: of the friend it follows, when it follows one.
- The hair the host dealt is the one in the lobby's other windows; a kept run keeps the look that was picked and not the one dealt.
- Whoever comes aboard at sea stands where there is most room, and the companions sit clear of a full row.
- The map's legend, the crew list and the friends one watches go in one order, and no two friends have the same short name in the legend.
- On a phone the mirror of "Tu pinta" makes room for the row of friends.

## Impact
- Specs: `art-pass`, `coop-networking`, `crossing`, `ui-shell`.
- Code: `coop_session.gd`, `crew_looks.gd`, `game_shell.gd`, `game_settings.gd`, `party_save_keeper.gd`, `hard_to_see.gd`, `night_darkness.gd`, `crossing.gd`, `crossing_companions_look.gd`, `short_names.gd`, `map_page.gd`, `run_hud.gd`, `spectate_view.gd`, `scene_panel.gd`, `lobby_screen.gd`, `oficio_screen.gd`, `pinta_screen.gd`, `finger_menus.gd`.
- With exactly 1 player, offline, nobody else is there to be told apart: the only change is that a kept run gone on with alone gives the host back their own hair.
