## Why

The owner asked for a full pass over the art, "looking at each thing by itself" (2026-12-22). The Recuerdos page holds everything a player keeps between runs, and it showed none of it:

- Nine keepsakes, each with a picture of its own in the bag, were nine rows of words.
- Eighteen cays, fifteen ways off and six endings were rows of words too, and what is still to see was twenty rows reading "¿?" that told nothing apart.
- The level, the points and the counts were numbers in a line, and the log's heading looked like one more of its lines.
- Its buttons were the only ones left without a picture.
- On a phone, "Lo visto" was squeezed into half the page by an empty list, and closed rows were as blue as open ones.

## What Changes

- **Every row has its picture** at its left end: a keepsake and a boost its own, each cay and each way off a small scene, each read ending a stamp. What is not won or seen yet is its dark shape, or an empty place for an ending.
- **What is looked at stands in a glass case**, twice its size, over the words about it.
- **The level, the points and the two counts of "Lo visto" are cells** after their words, and a line runs beside the log's heading.
- **An ending's picture is mounted** on the page by its four corners, and one to read has its place marked.
- **The buttons that turn the page have a picture**, the one of the side they lead to.
- **The summary's prizes** for a new cay, a new way off and a new ending show the picture the page will have.
- On a phone "Lo visto" takes the whole page, its button is as wide as the others, and a closed row is pale.

## Impact

- Specs: `ui-shell`.
- Code: `RecuerdosScreen`, `LoVistoPage`, `EndingStamp`, `PrizeRow`, `RunPrize`, `LevelBar`, `FingerMenus`; the new `RowPicture`, `AfterWords`, `PhotoMount` and the resource `VitrinaArt` (`vitrina_art.tres`).
- Art: `vitrina_*.png` in `assets/art/ui/`, drawn by the new `tools/art/vitrina.py`.
- No rule, number, saved value, message or word changes.
