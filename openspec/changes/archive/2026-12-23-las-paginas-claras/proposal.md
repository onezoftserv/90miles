## Why

The Recuerdos page is where a player comes to see what the runs left them, and it is hard to read at a glance. It opens on *Casete de son*, a closed keepsake, with the one won five minutes ago unmarked further down. "Finales" opens on "¿?" with the ending just read two rows below. The names of closed keepsakes stand at a contrast of 1.73 to 1, so what is left to win is what reads worst. The tick of a chosen keepsake is five pixels wide. With every boost bought the page goes on showing 12 points and a price on everything, and with too few points it does not say how many are missing.

And no list in the shell shows that it goes on: the scroll bar is drawn 0 px wide, though the spec has asked for the kit's bar since the paper windows. A summary with four players looks as if it ended at the frame.

## What Changes

- What was won and not looked at yet has a badge: on its row, on the button that turns to its side of the page, and on the title's "Recuerdos". The page opens with the focus on it. Looking at it takes the mark away for good.
- With nothing new, the page opens on the first keepsake that can come (or ending read) and not on a closed one.
- Closed keepsakes, unread endings and boosts out of reach are pale rows with dark letters, over 4.5 to 1.
- A keepsake that can come has the kit's check box.
- A boost says how many points are missing, or what giving it back returns. "−" is out while there is nothing to give back. With everything bought the points say so.
- The scroll bar is 6 px wide, with 3 px between it and the list, on every screen that scrolls.

No price, point or number of the game changes.

## Impact

- Specs: `ui-shell`.
- Code: `perfil.gd`, `perfil_merge.gd`, `recuerdos.gd`; `recuerdos_screen.gd/.tscn`, `title_screen.gd`, the new `new_badge.gd`; `game_theme.tres`; `en_menus.json` and `en.po`.
- The profile gets one more list (`recuerdos/unseen`). A profile without it has nothing marked.
