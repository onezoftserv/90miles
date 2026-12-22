## Why

The owner asked for a full pass over the art, "looking at each thing by itself" (2026-12-22). Looked at one by one, what the HUD says to the player had these faults:

- The notice, the crossing's line, the notes, the signs and the libreta's page are windows as wide as the longest text could ever be. A short line sits in a long empty band, and a long one leaves a row with one word.
- The quick-chat wheel is a transparent square with eight words floating on it. Nothing says which one is picked but a change of colour, and words run over whatever is behind.
- Windows cover each other: the libreta's page lies on an open crafting list, the prompt shows through the wheel, the rest hint is pushed down on top of the player.
- The prompt's words touch its edge.

## What Changes

- Every one of these windows is as wide as its words, up to the width it had, and stays centred where it was. A text of more than one row breaks into rows about as long as each other.
- The wheel is a dial: a disc with an arrow in the middle and eight small windows round it, each as wide as its phrase. The picked one has the selected slot's look. A mouse over a phrase picks it.
- A page of the libreta waits while the crafting list, the item's card or the wheel is open over its place. The rest hint waits while a window lies on its strip; a line told for a while still steps under it. The prompt hides behind the open wheel.
- The rest hint gets a window, the libreta's page a rule under its heading, the prompt 3 px of room round its words, and the speech bubble loses the corner pixels.

## Impact

- Specs: `ui-shell`, `inventory-hud`, `coop-networking`, `libreta`.
- Code: `HudStyle`, `Letra`, the HUD's scenes and scripts, the theme. Drawing only: no text, rule, time or message changes. The page that waits keeps its full reading time.
