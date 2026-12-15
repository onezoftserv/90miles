# Proposal: los-lancheros

## Why

`docs/BESTIARY.md` #35 lists the smugglers (los lancheros): a go-fast boat on the far chains, by night, rare, that will carry you for everything you own or rob you, 50/50; the counter is to deal with a Músico or El Chino present, or to hide. Nothing on the far keys at night is a person yet, and nothing in the game asks a player to weigh what they carry against a faster crossing.

## What Changes

- **A new standing NPC, `lancheros` ("Los lancheros").** One crew a run at most, on 30 % of runs (one roll from the run seed). They stand on a beach of a far island (reef, rock, lighthouse, storm or shipwreck chain, islands 3 to 6) and are there only by night, while their boat is beached: by day the figure and its talk point are hidden.
- **What they are tonight.** The first time they see a visible player (5 tiles; never a hidden or diving one) the island's roll says deal or robbery, half and half. A party with a Músico, or with El Chino along, always gets the deal.
- **The deal.** They call it. A talk hears the offer; a second talk pays: everything the player carries except keepsakes and secret things is handed over, the run's tow flag is set, and they shove off. The next crossing is towed a long way (60 % of it cut, by the boatman's existing tow rule). With nothing to pay with, they say so.
- **The robbery.** They call it; 4 s later every player they saw who is still within 8 tiles loses everything but keepsakes and secret things, and they shove off. A player who got beyond 8 tiles keeps it all. Nobody is hurt.
- **Hiding is the way round both.** A player who stays hidden or under water is never seen; at dawn they are gone.
- **The tow reads either file.** `LancheroTow.applied` takes its numbers from a boatman file or a smugglers file.

## Solo

Every rule holds with one player, and the smugglers are winnable alone: one player can hide, run beyond their reach before the robbery falls, or take the deal. `test_los_lancheros_solo.gd` drives one offline player through the real shell to the island where they stand (hidden by day; hidden player never seen; robbed but for the keepsake; running keeps it all; the deal takes all but the keepsake and tows the next crossing once; a Músico always gets the deal).

## Capabilities

- Added: `npcs-dialogue` ("The smugglers", "The smugglers' deal", "The smugglers' robbery"); `art-pass` ("The smugglers' boat beached beside them").

## Impact

- Data: `game/resources/npcs/lancheros.tres`, `game/resources/npc_smugglers_lancheros.tres`, `game/resources/dialogue/lancheros_talk.tres`, `game/scenes/npc/looks/lancheros.tres`.
- Code: `SmugglersData`, `SmugglersKeeper` (a new `NpcRole`), `NpcKeeper` (adds the role), `LancheroTow.applied` (reads a smugglers file too).
- Art (task 7): their go-fast boat drawn beached beside them (`creatures/lancha_lancheros.png`, `LanchaArt`, `LanchaLook`), a child of their figure so it shows and goes with them; art-pass "The smugglers' boat beached beside them".
- Not in this change: the boat at sea during a crossing.
- Docs: `docs/BESTIARY.md`, `docs/CONTENT_MANIFEST.md`, `TASKS.md`.
