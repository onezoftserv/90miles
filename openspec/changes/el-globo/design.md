# Design: el-globo

## References

- **Don't Starve Together** (`docs/REFERENCE_DST.md` "Examine lines"): spoken lines sit over the speaker's head as plain text. Borrowed: over the head. Changed: our plate (#152) needs a tail to tie it to its speaker, since DST's text has no box.
- **Shattered Pixel Dungeon** `effects/FloatingText.java` and `ui/Toast.java`: text appears at once and fades at the end. Borrowed: the fade at the end.
- **Brogue CE** and **DCSS**: speech goes to the message log; nothing over the map. Not borrowed.

## Decisions

- D1. The tail is drawn by the bubble in the same `_draw` as the plate, from the plate's rect, so it follows every placement rule the bubble already has.
- D2. The pop-in offsets the placed position (`pop_px`), so stacking over prompts and marks is computed from the bubble's true place.
