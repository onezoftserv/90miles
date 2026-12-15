# Design: el-gallo

## References

- **Don't Starve Together** (wiki "Day-Night Cycle" for the clock; the dawn emphasis is [unverified] and from the game as played): the clock face marks the start of each day with its count. Borrowed: making the new count stand out for a moment.
- **Shattered Pixel Dungeon** `ui/StatusPane.java` (the depth number) and `scenes/InterlevelScene.java`: a new depth gets a banner. Rejected: a banner, which would cover the dawn the player wants to see.
- **DCSS** `_print_stats_*` (a changed stat is shown in a highlight colour for a turn) and **Brogue CE** (no day count): borrowed DCSS's "a changed number shows in a highlight colour for a moment".

## Decisions

- D1. The colour is the selection's sun yellow (HudStyle.SUN), already the HUD's "new or chosen" colour.
- D2. `ClockStrip` keeps `shown_day` and ages the colour in its own `_process`, so RunHud's per-frame `show_climate` only reads.
