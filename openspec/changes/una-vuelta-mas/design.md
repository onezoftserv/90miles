## Context

`label_watch` reads every label of a run-bot run for its language and its cuts, and looks at one label at a time. `words_watch` looks at each pair, in the order they are drawn, and counts the looks in a row. A look is `--every` seconds of the run, half a second in these runs, so three looks in a row can be a second and a half; `lo-que-no-cupo` has the finer count. Alone, a whole run gave one pair in one look. The same run with four players (seed 5) gave 33 pairs, 11 of them in more than one look, and gives 10 with this change, none of them in more than three looks in a row. Three more runs, hurried, new to the game and with large letters, led to decisions 6 and 7.

It looks once the picture is drawn. A first version looked at the start of the frame, before the HUD had found its places, and reported pictures that nobody ever sees.

## Reference games

- **Shattered Pixel Dungeon**
  - `sprites/CharSprite.java` (`showSleep`, `showAlert`) puts away the icon over a character before it shows another: one at a time. Borrowed for the sleeper's mark and the sleeper's words.
  - `ui/CharHealthIndicator.java` (`update`) hides the bar over a character whole when the character is not seen. Borrowed for a friend's words with no room.
  - `actors/mobs/Mob.java` (`yell`) writes what is said in the log, where nothing covers it. Rejected: we have no log, and the bubble says who speaks. Our own way for what matters, the plate at the view's edge, is there already for phrases.
- **Brogue CE**: `Monsters.c` (`summonMinions`) says a line only for a monster that is seen (`canSeeMonster`), in the message row. The same idea: a line one cannot place is not worth half a line.
- **DCSS** writes what is said in its message area: nothing to borrow (see `ultima-vuelta`).
- **Don't Starve Together** (our notes, `docs/REFERENCE_DST.md`): no page we read says what becomes of a line said at the edge of the screen. Nothing borrowed.

## Decisions

1. **Hidden, not moved to the edge.** What a friend says by themselves (the heat, a scratch, a smoke far off) is company: its time runs while it is hidden, and a line hidden to its end is not said again. A plate at the edge for each of those would fill the edge. What a friend chose to say, a quick-chat phrase, does go there.
2. **Only a friend's words.** A player's own words are always drawn, even with no room: they are about their own body. The people of the island keep theirs too, half covered or not: a guard's "¡Alto!" is a danger.
3. **By `visible`.** Whoever stands clear of a bubble (names, floating numbers, arrows, the dark of the night) asks whether it is on show, so nobody makes room for one that is not there.
4. **The meters' window tells.** The row of Ánimo comes and goes on a timer of the meters' own step, which runs after the HUD has placed the raft's window. Asking the meters for their rows a second time did not help; hearing `window_resized` does, whoever changes the size.
5. **The side stays until it is covered.** The order over, under, right, left holds for a new mark and for one whose side was taken.

6. **Own words first, only when there is no room.** The rule of `primera-vez` stands: the older line stays and the newer one goes over it. Only a player's own line that would end under a window turns it round, once, for as long as it is up. Turning it round always would make friends' lines jump each time one speaks. What an islander says keeps its place against it: a line of danger must not make way for a thought.
7. **The words follow the dark, not the other way.** `words_from` moves only their share of the same fade: nothing lasts longer, and the line is up whole for the same second and a half.

## Risks

- A friend's line can come and go while they walk along a window's edge. It lasts four seconds, and half a line did the same and looked broken.
