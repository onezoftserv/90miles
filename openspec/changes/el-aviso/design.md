# Design: el-aviso

## References

- **Don't Starve Together** (wiki "Examination Quotes" and the characters' "action fail" quotes; how they appear is [unverified] and from the game as played): a failed action gets a short spoken line that appears over the character and fades. We already speak refusals in the notice row; borrowed: the line's appearance and fade.
- **Shattered Pixel Dungeon** `ui/GameLog.java` (new log lines fade in from a highlight colour): borrowed the idea that a new line moves a little so the eye catches it.
- **DCSS** `message.cc` (new messages since the last turn are shown brighter) and **Brogue CE** `message()` (new messages fade from bright to normal): kept our single line, borrowed the emphasis.

## Decisions

- D1. The rise is stepped by whole pixels (`floor(up_s / POP_STEP_S)`), never a smooth slide, at native resolution.
- D2. The fade only runs on refusals longer than FADE_S, so a short line is never shown half-faded.
- D3. `shown_text()` still answers the refusal until its time is up, faded or not, so every test and caller reading it is unchanged.
