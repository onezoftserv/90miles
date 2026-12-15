# Design: primera-vez

## How the review was done

`tests/manual/capture_newcomer.tscn` starts the real `GameShell` with a fresh settings file and profile (a first launch), shoots the title, starts a solo run and plays it like someone who has never seen it: walking loops with the arrow actions, an interact press every 1.5 s. Every 6 s it writes a shot and every visible Label, RichTextLabel and Button text under the shell, marked NEW the first time it appears. Two sessions (240 s drifting out to sea, 150 s looping on the sandbar), plus the run bot's `--events` timeline and per-island stays over seeds 1-20. Shots and the text log are in project files `newcomer/`.

## Findings not built here (ranked, in project memory `newcomer-review`)

4. Swimming empties energy in about 35 s; only the bar's arrows say so (partly answered: the how-to-play page ends "Nadar cansa.").
5. Off the crossing, 0 energy at sea does nothing: a lost newcomer drifts with only the edge arrow. Dead time.
6. Islands 3-5 are 20-100 s pit stops for a player who carries the raft; islands 1 and 2 take about nine minutes each.
7. Thirst ends most runs and reef islands have no drink spots; nothing says where water comes from after the jugs.
8. The first-launch name box covers the title menu and clips the description panel.

Kept on purpose: the coast guard's first pass at about 72 s on day 1. Its "La lancha. Agáchate y no respires." is the game teaching hiding at the moment it matters.

## Decisions

- **D1. "en 14h", not a clock time.** Showing 06:00 would be honest but makes the player subtract to know how long until dark, which is what the row is for. One word keeps the countdown and stops the misreading. The room comes from the gaps and the strip (48 px is a clean 15 s a pixel), not from the phase word (Atardecer needs its 72 px). The time left now has a fixed width, so the row stays 228 px whatever it reads (before, "14h" and "2h" already differed).
- **D2. The newer bubble moves.** The older one was there first and is being read; moving it would jump text under the reader's eyes. The newer one goes straight above, so its tail no longer touches its speaker, which is acceptable for a line that lasts a few seconds.
- **D3. A libreta page, not a tutorial.** The card already opens every run with the promise, never pauses, and leaves on its own; a second page costs nothing and leaves nothing on screen. Two runs, because the first may end in a minute. No arrows, no forced steps.
- **D4. Keys from the input map** (`InputLabels.label_for`), so a rebinding or a gamepad shows its own names.

## Reference games

- **Don't Starve Together** (wiki pages "Clock", "Controls"): the clock is a dial with day, dusk and night segments, read at a glance with no number; the game shows no tutorial and many new players are lost. Borrowed: the countdown to dark is what matters; we keep our strip and make the number say what it counts. Rejected: no help at all.
- **Shattered Pixel Dungeon** `windows/WndStory.java` and `journal/Document.java` (the adventurer's guide pages): short story or guide pages show at the start and at first encounters, and are dismissed with a tap. Borrowed: a dismissable page at the start of the first runs, not a forced tutorial.
- **Brogue CE** `src/brogue/RogueMain.c`, `welcome()`: one welcome line on the first level telling you how to get help. Borrowed: say it once, early, in one place.
- **DCSS** `crawl-ref/source/tutorial.cc` / `hints.cc`, `hints_new_turn` and the `HINT_*` events: hints mode shows a line the first time each thing happens. Rejected for now: a hint per first event needs a hint system; the one page answers the worst gap (nothing about controls) first.

## Measured

No balance change. The capture after the change shows "en 14h" in the clock row and the page with "WASD: caminar. Shift: correr. Ctrl: agacharte y esconderte. E: recoger, abrir y trabajar. F: usar lo que tienes en la mano. Nadar cansa." (project files `newcomer/after_how_to_play.png`).
