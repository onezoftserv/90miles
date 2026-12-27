## Why

Whole runs had been read as a Pescador and as a Balsero. Twelve more, in Spanish and in English, were played with the six trades nobody had read: Maestro, Mecánico, Médico, Músico, Ex-militar and El Recomendado. Much of what a run says is written for anybody, and is not true of everybody. A Maestro, who holds the course through the Gulf Stream from the first day, is given that as the prize of a level. A Médico and a Músico, who begin with something in the hand and every meter full, read "Salud +5 (cabían 0)" on their first beach. El Recomendado says the same two slogans of his thirst all run long, for he has no other line. And some things are false for every trade in a run that goes a little out of its way: a hurricane that says "tie the raft" where there is none, a thought about a fire in a downpour, the news of a loosened raft that comes back after it was mended.

## What Changes

- A Maestro's level of Navegación never gives as its prize the course they already hold: it says what the level does give.
- What does not fit at all is said in words: "Salud +5 (no cabe)", "Health +5 (no room)"; of a raft with nothing to mend, "(ya entera)", "(already whole)". A gain that reaches the friends nearby is measured by whoever has the most room for it, and not by whoever holds the thing.
- El Recomendado has five slogans, and not two, for each step of thirst, hunger, heat and energy, and four for each step of Ánimo and Salud.
- The hurricane's warning, with no raft on the beach, sends the player to a roof and names no raft to tie.
- Nobody thinks of lighting a fire for company under a rain that puts fires out: they do once it has cleared.
- A raft that is mended takes the news of its loosening off the notice row, also when that line had been cut and waited to be read whole.
- Some twenty texts that did not hold for whoever read them: two route hints that send a player who has the compass to look for it, the notebook's first page of Ramón, Caridad and Papo, Papo's introduction in the hurricane, the red tide, the poison that goes away by itself, the Maestro's plea to the captain, and others. All of them, with what they replace, are in `lines.md`.
- `screen_diary.tscn` takes `--oficios=a,b,c`: the trade of each run.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `endings-progression`: a level's notice gives nobody what they had.
- `ui-shell`: no room for a gain, the slogans of a whole run, the warning with no raft, no fire in the rain, a mended raft's news.

## Impact

- Data: words in `game/resources/dialogue/`, `hud_text.tres`, `hurricane_tuning.tres`, three chains and one background.
- Code: `Practica.news_line`, `HudText.useful`, `HurricaneWatch`, `LandingWear`, `MeterVoices`; a few lines each.
- No rule, number, chance or save changes. A player alone and one of four read the same.
