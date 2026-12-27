## Context

`RestOverlay` shows its line in a strip under the goal, outside the session's tree. `RunHud.panel_rects()` lists the HUD's windows, and everything drawn over the world asks it, or a list built on it, where not to be. The rest line is not one of them, because the line itself steps down under those windows and would step down under itself. `prompt_avoid_rects()` is that list with the line in it; since `dos-lineas` the prompt asks it, and since `ultima-vuelta` the bubbles.

## Goals / Non-Goals

**Goals:** no text or sign of the HUD lies on the line about resting.

**Non-Goals:** the line's own place, its words and how long it stays; what stands in the picture's corners.

## Decisions

1. **The others ask the same list as the prompt.** One list for all that is drawn over the world; `panel_rects()` stays as it is for the line itself.
2. **What gives way is what floats, never the line.** The line answers the player's own press, or says for as long as it holds that one can sleep here. A float is born in another place and one already there fades sooner; a call takes the nearest free place; an arrow slides along its edge. All of that is what they do for any window today (`las-letras-en-su-sitio`).

3. **Under a paper the line gives way**, as under the card and the note today: a paper is long, was opened first and closes at a press. A standing hint ("one can sleep here") waits until it is closed; an answer is shown under it.

Reference games:
- Shattered Pixel Dungeon: `FloatingText.push` (`effects/FloatingText.java`) moves a text that would lie on another over the same head. Borrowed: texts never share a place.
- Brogue CE: `displayMessageArchive` and `message` (`src/brogue/IO.c`) keep the answers to the player in rows of their own, over the map. Borrowed: nothing of the world is written there.
- DCSS: the message pane (`crawl-ref/source/message.cc`) is a region of the screen apart. Same idea.
- Don't Starve Together (wiki page "Sleeping"): the refusal to sleep is said by the character over their head, so it cannot meet a call from far. Rejected here: the bubble is for what they say, and the reason can stand for minutes.

## Risks / Trade-offs

- An arrow at the top edge slides to a side while the line is on show, two seconds and a half for a refusal.
