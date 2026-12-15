# Design: en-la-mala

## Context

Evidence is the review's staged worst case (`systems-and-meta.md` finding 4, screenshots `shots/busy/02_busy.png`, `01_meters_zoom.png`, `02_bottom_zoom.png`): ten rows in the meters window, "Visione 80" clipped in the 56 px label column (`meter_bar.tscn`), the meter voice and the squall line unreadable under the sunstroke blur (a screen-space `ColorRect` in `MetersHud`, drawn over everything in the world, speech bubbles included, since bubbles are children of the speaker's body), and a práctica level-up on the notice row, which had nine writers and the rule "a new line replaces the old one".

## Decisions

- **Ánimo keeps its name; its word is said once.** The label column cannot hold "Visiones" and still say "Ánimo". The tier already shows on the whole screen (the veil's colour loss and dark edge); what the row lost was its identity. So the label always reads "Ánimo" and the mark goes to the notice row as news when it changes (`AnimoVeil.mark_changed`, `RunHud._on_animo_mark`), for the local player's own body only. A mark that lifts says nothing: the veil clears.
- **Three ranks and one waiting slot, not a log.** REFUSAL > ALERT > NEWS. A lower line waits behind a higher one; a higher line covers a lower one, which waits; an equal line replaces (a newer refusal makes the older stale). The slot holds one line; a lower line never pushes a higher one out of it. A line that has waited 8 s is dropped: a level-up minutes late is noise. `process_priority = -10` makes the row end its line before a writer reads it in the same frame, so a standing warning re-shows on the frame its line ends and no waiting news flashes for a frame.
- **The raid warning stands over news.** It already re-showed its 1 s line whenever the row was empty; now it re-shows whenever the row holds nothing at alert rank or above, and is not already waiting. A refusal shows over it and it comes back from the slot.
- **Cut the bubbles out of the blur.** Moving bubbles onto a CanvasLayer above the HUD would rewrite the bubble's head anchor, stacking and tail (el-globo, primera-vez). The blur shader instead discards its fragments inside up to eight rects, which `MetersHud` hands it each frame from every `SpeechBubble`'s own `screen_rect()`, brought into the blur's pixels and grown 1 px. Each panel duplicates its blur material so two HUDs in one process never share rects.
- **Icons from pixels.** `StatusIcons` builds Picao's man o' war, Envenenao's skull and Quemao's flame as 7×7 images in the HUD's outline and each row's colour, the way `SoakLook` builds Mojao's drop: no new art file, nothing to license.
- **Not done here.** Album pages: the libreta's left column scrolls (up/down, D-pad, wheel), so the album's last rows are reachable; the review's frame was a still. Collapsing the status rows into one strip of icons is the review's M fix and changes the window's layout spec; it is a TASKS.md item of its own.

## Reference games

- DCSS `message.h` `msg_channel_type` and `message.cc` (channels such as `MSGCH_DANGER` and `MSGCH_WARN` ranked above `MSGCH_PLAIN`): borrowed, lines of different weight are not equal on screen.
- Shattered Pixel Dungeon `utils/GLog.java` (`GLog.w`, `GLog.n`, `GLog.p`, `GLog.h`: warning, negative, positive and highlight lines): borrowed the idea that a line has a kind; rejected the scrolling log, since our row is one line on a 640×360 screen.
- Brogue CE `Rogue.h` `REQUIRE_ACKNOWLEDGMENT`: rejected; a line that waits for a key press stops a real-time co-op run.
- Don't Starve Together, wiki pages "Sanity" (the brain badge keeps its place and name while the screen itself shows insanity) and "Wetness" / "Temperature" (states shown as badges while they apply): borrowed, the meter keeps its name and the state shows on the screen; DST's speech is never hidden by its own screen effects, which is the bubbles' rule here.

## Risks

- A writer that relied on replacing any line now waits behind a higher one. The ranks were set per writer, and refusals keep the default rank, so a press is always answered at once.
- The blur's discard leaves a sharp rectangle in a blurred screen; it is the size of the plate and reads as the bubble.
