# lo-prometido

## Why

A second read of what the co-op rules promise against what the game does found places where they part, most of them in
`uno-se-apura` (2026-12-23). Two of them can cost friends their raft or leave somebody ashore with no warning; the rest
say on the screen something that is not so.

## What Changes

- The second press of a launch goes only if it leaves the friends the first one named. If another would stay, it warns again.
- With two friends rowed away by the guard together, the tide counts both for the raft it brings back, not only the last.
- A broken raft floats again with wood from several bags: two friends in the water with one piece each are enough, as the
  line says ("Vuelve con 2 maderas y flota").
- Whoever loses the line while everybody else already waits on the next shore reads the 30 s their place is really kept,
  not 90.
- Binoculars or a board in the hand of somebody too tired to leave name nobody as staying.
- The one who would stay reads "¡Pega un grito, que te deja!", without "Corre", which could not help whoever has no place.
- Three or more who stay are "Se quedan 3 en tierra": they may be friends and not companions.
- The note of who took the raft waits until the libreta or the map is closed.
- Older rules that still said one press is enough now say two, and "A friend who leaves first" says what the sea may lay again.

With exactly 1 player only words change: three companions who stay are "en tierra", and an item that starts a route names
no companion while its holder is too tired or bleeding to leave.

## Impact

- Specs: escape-routes, inventory-hud, island-generation, coop-networking, crossing, ui-shell
- Code: `island_routes.gd`, `route_stay.gd`, `sandbar_island.gd`, `crossing.gd`, `coop_session.gd`, `game_shell.gd`,
  `host_lost_screen.gd`, `run_hud.gd`, `hud_text.tres`
