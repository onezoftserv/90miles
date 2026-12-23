## Why

The owner asked for a full pass over the art and its motion (2026-12-22). In the recordings, travel, launches, landings and deaths fade, but the first and the last moments of every run were bare cuts: one frame showed the menu and the next the island with the card, a line said, the prompt and the whole HUD at once; the summary became the title, or a new run, in one frame. The last breath of a run of an hour was black 0.4 s later, the same as a walk to the next island. The endings' pictures, the reward for the whole run, stood like paper dolls while their captions popped in and pushed one another up, and the card became the totals on a cut. In La captura the bars glided while the HUD vanished in one frame, the card stood there in one frame, and the officer talked with a face that never moved.

## What Changes

- **A run begins and ends on a page turned**: menu to run, summary to run, run or summary to title or lobby go through the fade that travel has. The next screen is there and works at once; a press skips the page. From menu to menu there is none.
- **What is read first waits** for the first picture with all its time: the libreta's first page and the first line somebody says.
- **A death closes on whoever fell last**: the game stays in view for 0.6 s, the dark closes round them in a circle, rests on them and shuts, and the summary comes up out of it within 3 s. Any other end that is no landing stands one step dimmer for 0.35 s, then the dark falls over 0.8 s. The cross of the fallen is planted after that, not on top of them in the same frame.
- **Every fade goes in 8 even steps** instead of a smooth ramp.
- **A press in the dark picks nothing** on a menu or a summary that nobody can see yet; it only clears the screen.
- **No night falls or lifts behind a fade**: a run's first picture is clear, and one gone on with at night is dark at once. The first seconds of every run used to darken and then lighten.
- **The endings' pictures live**: people breathe out of step, palms lean, a gull crosses with its shadow, the cutter's deck rides the swell. The album's photos stay still.
- **Captions arrive one after another**: the new line rises into its place while the paper grows and the older ones walk up. Between the landing card and the totals there is a page.
- **La captura is one movement**: the HUD thins away in four steps and the strip goes down while the bars come in fast and settle and the card slides up with them, and all of it goes back the same way.
- **A portrait talks** while its line is written, there and in every talk with an NPC.

## Impact

- Specs: ui-shell ("A run begins and ends on a page turned" added; "Screen fade", "Fade at the run's end" modified), endings-progression ("The ending's picture lives", "The captions arrive one after another" added; "No skipping the summary", "The landing card" modified), guardacostas-stealth ("Capture staging" modified), npcs-dialogue ("The speaker's picture talks" added), weather-daynight ("Night darkness" modified).
- Code: new small files `EndingLife` (`game/scripts/art`), `LineFeed`, `HudCurtain`, `PortraitTalk` (`game/scripts/ui`); `ScreenFade`, `GameShell`, `SummaryScreen`, `LibretaEnding`, `CaptureStage`, `ScenePanel`, `NpcTalkPanel`, `RunHud`, `InventoryStrip`, `LibretaCard` and `SpeechBubble` a few lines each; two numbers in `fade_tuning.tres`.
- Drawing only: no rect, size, font, text or reading time changes, nothing is sent, and no run waits for a fade.
- The world runs under a run's first page for up to 0.95 s, as it has run under every travel.
