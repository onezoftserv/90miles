# Design

**Reference games.** None of the three roguelikes has a stick on the glass: Shattered Pixel Dungeon is played by taps on the map (from memory, the checkout was not at hand), and Brogue CE and DCSS with keys. Our notes on Don't Starve Together say nothing of a phone. Borrowed: nothing.

**D1. Android's own way of asking.** `View.setSystemGestureExclusionRects`, since Android 10, which is also the first with the gesture. Android's documentation gives an app 200 dp of each edge, and all of it to a game that hides the bars as ours does ([gesture navigation](https://developer.android.com/training/gestures/gesturenav)). It says too that a game should ask only while it is played, and so this does.

**D2. The menu's edges stay the phone's.** A player closes a menu with the gesture they close everything with. While they play, the menu has its button on the glass.

**D3. Said once.** `PhoneFrame` says each picture whether somebody plays, and `PhoneEdges` tells Android only when the answer or the screen changes.
