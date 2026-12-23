## Why

The bot played two careers of ten solo runs with the new nicknames (2026-12-23), and 17 of the 20 summaries said the same one: "Vecindad del Cocotero: bajó 22 cocos." A lone player drinks some twenty coconuts a run and the mark was eight. The first run of the novice, who reached the fifth island, read "Perfil Bajo: nadie le vio hacer na'."

Of the sixteen things counted, a lone run did three: coconuts, crafts and bites. Most of the rest need a friend.

## What Changes

- A nickname the host has not read goes before one they have, as the summary's jokes do since `ese-ya-me-lo-se`. It is still for something the player did past its mark, the same on every screen, and no two players share one.
- Three more things are counted, all of which happen to somebody alone: meals, falls into the sea, and guards who saw them.
- 15 more nicknames, 35 in all: a second or third one for what everybody does in every run, and two more for whoever did nothing much.
- The marks move to what a run holds, measured on the bot, and the commonest things have a low one too, so a run that ends on the third island is called something it did.

## Impact

- Spec: `endings-progression` "A nickname for each player".
- Code: `nombretes.gd` (`deal` takes what was read), `nombrete_data.gd` (`id`), `nombretes.tres`, `run_summary.gd` (`nickname_id`, kept as read), `fechorias.gd` (three deeds at the end); one line each in `item_user.gd`, `crossing.gd`, `patrol_route.gd` and `search_capture.gd`.
- The ids go with the list of read lines the host already sends. Exactly 1 player offline sends nothing. Nothing in the simulation reads any of it.
