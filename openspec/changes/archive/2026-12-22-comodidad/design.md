# Design

## Reference games

- **Shattered Pixel Dungeon** (`SPDSettings.java`, `PixelScene.shake`): the screen shake is its own setting in steps from none up, multiplied into the shake where it is drawn, and a second font can replace the pixel one. Borrowed: both ideas. Its steps above normal are rejected: nobody asked for more shake.
- **DCSS** (`options_guide.txt`, `flash_screen_message`): flashes are a list the player writes. Rejected: a list of patterns is no help to someone who must avoid all of them. One switch that covers every flash.
- **Brogue CE**: nothing read that bears on this.
- **Don't Starve Together** (our notes, `docs/REFERENCE_DST.md`): the screen shakes and warps as sanity falls. Our notes say nothing about its options, so nothing is claimed or taken.

## Decisions

**D1. Large text is the menus' own font at the size it was drawn for.** Doubling the 8 px font would fit 35 letters to a line. Pixelify Sans at 16 px is crisp, half as tall again and measures within a few percent of the small font's width, so lines break almost where they did and only heights change. A sign and the libreta's card widen from 240 to 336 px, between the meters and the teammate list, to grow down less.

**D2. Where it applies.** The windows with words to read, whose height already follows their text. Rows packed to the pixel stay as they are.

**D3. Holding is sent as tapping.** `PlayerInput` turns a held key into 8 ticks down and 8 up while the body is gripped. The host rolls the escape it always rolled (one press a second is enough), so there is no new message, no new odds and nothing to trust from a client. A fast tapper and a holder have the same chance.

**D4. The shake leaves "Reducir destellos".** They are different needs. A settings file from before keeps the shake off if it had the flashes reduced.

**D5. A blink that means something is held lit, not removed**: the siren, the drone's light, a patrol chip and the end of a windup stay on.
