## Why

With every window and sign of the game finished, all of them were photographed once more, in both languages and with both sizes of letter, and looked at by people who had not made them. They found some fifty small faults that whoever draws a thing no longer sees. The accents of a HUD word and the first row of a key's cap were cut off ("Mediodía" with one pixel of its accent, "[E]" with no top). A window over the title or the settings had half words sticking out round it. A check box in a run looked ticked when it was not. A last row held one short word. A friend's name was a smudge under a prompt.

## What Changes

- Words of the HUD are drawn whole: accents over capitals, and every row of a key's cap. The first page that teaches the keys draws them as keys too.
- A window opened over a menu stands alone: what it covers goes and the page behind is dark. The windows of a run's menu are opaque. In a run a check box that is off is empty, a closed oficio looks closed, and a button that waits can be read.
- No text of a menu, a page, a notice of a person or a card leaves one short word alone on its last row, and a count never leaves its thing on the next one.
- In a scrolled list the yellow ring is drawn whole at both ends, and no half row stands on the window's edge, the libreta's page too.
- The libreta's route has names ahead that can be read, the sea reaches both shores, a stop's name has no border through it, and on the map a bench or a sign steps out from under a roof or a raft.
- Where two signs of the HUD met, one gives way whole: the tide mark and the compass under a paper, the raft's chip and a companion's badge under an open list, a friend's name under a prompt or a plate. A plate looks for the side with nobody on it, a bubble for one clear of the dominoes, and a sleeper under a palm sees its crown.
- Small settlings: the mirror of "Tu pinta" with room over the hair, a photo's corners whole, a boss's bar whose mark is no accent on the line under it, the lobby's buttons in two even rows, a trader's answer in a colour of its own, a friend's name cut at a word.

## Impact

- Specs: `ui-shell`, `libreta`.
- Code: `hud_style.gd` (rows that end well), `menu_look.gd` (what a window hides, the ring, the dark look), the menus' windows, `libreta_page.gd`, `map_page.gd`, `run_hud.gd`, `name_tag.gd`, `party_marks.gd`, `rest_overlay.gd`, the HUD's labels, `game_theme.tres`, two pieces of `ui_kit.json`, the médico's picture.
- Drawing only: nothing on the host changes and nothing new is sent. Alone the HUD is the same without the friends' signs.
