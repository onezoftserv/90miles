# Design

**Reference games.** Shattered Pixel Dungeon, the one of the three that lives on phones, takes gamepads and keyboards there too, and shows its key names once one of them has been used (`ControllerHandler.java` and `KeyBindings.java`, from memory: the checkout was not at hand). Its toolbar is also what a mouse presses, so it stays. Brogue CE and DCSS are played with keys. Our notes on Don't Starve Together say that its lines follow the device used last, as ours do on a computer. Borrowed: whatever was used last is what the game speaks of. Rejected: a choice in Ajustes, which nobody would look for with a gamepad already in their hands.

**D1. Two questions where there was one.** `TouchNames.on` said that the game runs on a phone, and also that its player plays with fingers. The first is still that: a phone's menus keep their size, its lobby sends an invitation, its files are where a phone keeps them. The second is `TouchNames.glass()`, and what asks it is what depends on the hands: the names of the buttons, a tap that crouches, a first tap that only shows, the motor that shakes.

**D2. The glass says who it is.** Its events come from a device of their own number. A gamepad is number 0 on Android, which was the glass's before, and the two could not be told apart.

**D3. Before the game hears it.** `PhoneFrame` listens to the window and not to its own `_input`, which comes after the view inside it: the line that answers the first press already names the right button.

**D4. What is not a press.** A stick at rest drifts. The phone's own keyboard speaks in keys while a name is written. The volume keys are keys too. None of them puts anything away.

**D5. A finger that finds the glass away presses nothing on it.** In play the whole of that touch is swallowed, or a walk would begin under it. With a window or a menu open it still presses what the picture shows there, a row or a button of the window, which the player does see; only the buttons that were not drawn are left alone.
