# el-cristal-explicado

## Why

On a phone "Controles" is the computer's list with its columns of keys taken out: fourteen small pictures and fourteen words, in the small letters, with nothing that says where on the glass each button is. Its own "Volver" is 18 pixels of the picture high. Ten round buttons are new to whoever starts, and this card is where they look for what one of them does.

## What Changes

- On a phone, and only there, the card shows the player's own glass in small: every button of play where it is, with a line from it to what it does, and the stick with how to walk and how to run.
- It is drawn from the buttons that are really there, so a phone with bars at its sides and one without each see theirs, also with the camera hole at the other side.
- Words in the middle say what has no button of its own: a slot of the bag, a row of a list and the notice over a thing are tapped where they are.
- In a run played alone the chat's button is not there, and neither is it in the picture.

## Impact

- Specs: `phone-play`.
- **Windows looks and plays the same.** The card's scene and script do not change: its list is hidden by `FingerMenus`, which only `PhoneFrame` calls, and the picture takes its words from it.
- `TouchControls` draws a button through a function that the picture uses too.
