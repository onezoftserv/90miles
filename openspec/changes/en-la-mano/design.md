# Design

**Reference games.** Shattered Pixel Dungeon, made for phones, has a box for the vibration that shakes once as it is ticked, and shakes on a long press (`WndSettings.java`: `chkVibrate`; `Button.java`: `Game.vibrate(50)`; read for `el-mando-tiembla`). The box and its sample are already ours; shaking for the interface stays rejected: a thumb never leaves the glass here, and what shakes is what happens to the body. Brogue CE and DCSS are played with keys and have nothing of the kind. Nothing here rests on Don't Starve Together. The other words for a phone are borrowed from nobody.

**D1. One list of what shakes.** The bank already says how hard each sound shakes a gamepad's two motors. A phone has one motor and many have one strength, so the two become one strength (the heavy motor, or six tenths of the light one), and a softer shake is also shorter: 40% of its time at the softest. Under a tenth it stays still. A list of its own would drift from the sounds.

**D2. The phone's words stand before the shared ones.** Three ways were weighed. A second line beside each shared one, asked for with "am I on a phone", touches a dozen shared files that others are redrawing this week. A language of its own ("es_PHONE") would need every place that asks for "es" or "en" to know it. Taken: `PhoneWords` holds the few lines that change, by the Spanish they replace, and `PhoneFrame` puts them before the game's own table while it stands. A test reads every menu line and every HUD line in both languages with the phone's words in place and fails on one that names a key, a gamepad, a mouse, Windows or this computer, so a line written later is caught. The lines of windows that a phone never shows are listed there by name.

**D3. A line about the other computer stays.** "Si hospeda una computadora, que Windows deje pasar el juego" is still the first thing to look at when a friend's computer does not answer. Only "esta computadora" goes.

**D4. A tap is any key.** `RestKeeper` listens for a mouse button too, but the island is drawn in a view that the pointer never enters, on any system. On a computer the keys do it. On a phone the frame asks the keeper itself, and the tap touches nothing else.

**D5. The run's own clock is moved.** The run's length is the clock now less the clock at its start, so the start moves forward by the time away, read from the same clock: the time of day also counts the hours a phone slept, and the run's clock may not have. Only whoever keeps the length moves it. A friend reads the host's every few seconds.

**Not here.** The licences inside the program wait for the release page's change, which writes the text for every copy.
