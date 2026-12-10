# libreta-page: design

## Shape

`LibretaPage` (`game/scenes/shell/libreta_page.tscn`) is a view of the run menu, opened like Ajustes and Controles through `PauseMenu._open_view`, so the menu's "close one layer" rule (run-menu D3) and focus return apply unchanged. It stays on paper (`HudNote`), unlike the menu's other views, because it is the libreta itself: the card on the HUD and the landing card are the same paper.

The page is a spread inside (36,12) to (604,322), with "Volver" under it at (276,328) to (364,348):

- **Left, the writing.** The promise, then every entry of `Libreta.entries` in order, each a dim header over its text, in a scroll column. Up and down (keys, D-pad, stick, wheel) scroll it 20 px a press; the focus stays on "Volver".
- **Right, the route.** `Journey`'s miles as a vertical track to scale, Cuba at the bottom and land at the top (north is up, as on a chart). Each stop is a mark with "Milla n" beside it: ink once reached, hollow ahead. Each act's name stands left of its stretch with a bracket. Land is the journey row's green mound, named "Tierra". The party is the alert red: the stop it stands on drawn larger with its label in red, or a bar between two stops at sea. Above the track: "Milla 20 de 90" and the act's name, or "En el mar".

It reads three things this peer already holds: its libreta (`Travel/Libreta`, by node path), the island index (`RunHud.journey_index`) and the viewer's crossing progress (`RunHud.journey_progress`). It rereads them each frame and redraws only when the mile, the index or the number of entries changes, so a client reading it during a crossing sees the marker move. It sends nothing, writes nothing and never calls the keeper's `arrive` or `close_run`.

## Reference games

`reference/` was not cloned where this was built, so the three roguelikes are cited only as far as earlier design docs in this repo record them (`run-menu` design "Reference games", `hud-clarity` design, `la-travesia` design); nothing was read anew and nothing is taken beyond what those notes say. Before archive, a session with `reference/` should check the SPD journal window and DCSS's dungeon overview and add file and function names here.

- **Shattered Pixel Dungeon.** Recorded: the journal holds what the player has found, and its button flashes when a page is added (`MenuPane.flashForPage`, `Document.ADVENTURERS_GUIDE`); `WndGame` is the in-run menu, built from state (`windows/WndGame.java`). **Borrowed:** found text is kept and can be read again from the run's menu. **Rejected:** the flash on the HUD button (we have no journal button on the HUD; the card already shows each line once), and `WndGame` having no visible way back (run-menu kept "Seguir"; the page keeps "Volver").
- **Brogue CE.** Recorded: the depth number is the run's one progress figure and sits on a row nothing draws over (`IO.c` `printProgressBar`, `refreshSideBar`); `actionMenu` leaves views open in place. **Borrowed:** one figure, the miles, said the same way in the row, on the page and in each libreta header. **Rejected:** nothing new.
- **DCSS.** Recorded: `class GameMenu` (`main.cc`) puts "Return to game" first and the destructive entry last, set apart; `show_help` prints live data rather than a fixed picture. **Borrowed:** "Libreta" goes second, right under "Seguir", and "Abandonar viaje" stays last; the page is drawn from `journey.tres`, so another journey is a data edit. **Not verified:** DCSS's dungeon overview screen is the closest thing to our route page, but no project doc records its file or function, so nothing is claimed from it.
- **Don't Starve Together** (`docs/REFERENCE_DST.md` "Map and fog of war" and "Host pause"; wiki pages Map, Map/DST). **Borrowed:** the map is a screen the player opens over a game that goes on in co-op; ours freezes only in solo, as the run menu does. **Rejected:** per-player explored maps and fog of war (our notes already reject them for small cays; the route is the same for everyone and shows no terrain), and map icons for found things (the secret cay must never be a mark; secret-cay "nothing hints").

## Decisions (made without the owner, for review)

- **D1. A menu entry, not a HUD key.** No free key is left that a gamepad also has (Y is give, Back is crouch), and a map key that covers the screen in a real-time co-op game needs the same input hold the menu already has. Cost: two presses to reach it.
- **D2. Always there.** The button shows in every mode and on a bare session (a dev scene); without a libreta keeper the page shows the route alone.
- **D3. The route is to scale and vertical.** To scale, as the journey row is (la-travesia call 3). Vertical because the act names ("La corriente", 96 px) do not fit over their stretches on a horizontal track of 270 px, and because north-up reads as a chart.
- **D4. The party in red, not sun yellow.** The row's sun yellow has almost no contrast on cream paper; the alert red is the palette's only strong mark on it.
- **D5. Stops have miles, not names.** Generated islands have no names yet, and naming the stop ahead would spoil the chain. The secret cay is never drawn; a party on it shows at the stop it came from.
- **D6. The opening card moves under the rows instead of being shortened.** Checked rects at 640×360: meters (4,4)-(136,90) with the raft chip under them, clock (152,4)-(380,18), journey row (152,20)-(380,30), objective row (152,32)-(380,42), weather (384,6)-(464,16), needle (384,20)-(408,44), teammates from x 502, the player's figure about (312,150)-(328,180). The band (200,44)-(440,144) holds the tallest card (8 lines) and touches none of them, so the card goes to (200,44) and both rows stay up. Shortening instead would have cut a 180-character promise below its reading time. Two exceptions: at sea the crossing's strip (220,68)-(420,80) owns that band, so the card keeps the sign note's place (200,22) and the rows yield as before; while the secret's note label (140,46)-(500,66) shows, the card sits 2 px under it. `RunHud.paper_over_rows` now asks whether a card's rect reaches the rows' band instead of whether any card shows. The card joins the interact prompt's avoid group. The sign note itself has not moved and still hides both rows.
- **D7. Off-journey crossings read progress 0.** `RunHud.crossing_off_journey` is true when the history's current entry is off-graph (the party is on the cay) or the island keeper's `next_id` names an off-graph layout (the party sails to it). Today nothing sails to the cay (it is reached only by test travel), so the second half is ready for the route that will. The marker rests on the pip of the island left instead of disappearing, so the row still says "at sea".
- **D8. The give row is marked like quick chat.** "Dar objeto (en grupo)" on the title, left out of a solo run's card.
- **D9. Patrols stay in "Difficulty scaling".** The task that opened this said per-head scaling replaced both old rules. The resource rule was replaced; the patrol rule is still live as creature data (`patrol_boat.tres` `party_extra_count_every_n_players = 2`, read by `CreatureSpawner`), so the delta keeps it and says where it lives.

## Risks

- The page's scroll column is untested with a real gamepad; the D-pad and stick reach it through `ui_up` and `ui_down` only.
- A player who joins mid-run reads "Día 1 · Milla 0" over their promise and gets an arrival line for the island they appeared on. Kept: the promise was made before leaving, and the line is theirs.
