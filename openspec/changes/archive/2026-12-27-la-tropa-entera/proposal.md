# What each of a party reads

## Why
Twelve more whole runs of the bot were read as the screen shows them, eight of them with three or four friends (2026-12-27). Lines written for whoever is alone, or for the one it happened to, reached the others.

- Two friends said the same words over their heads, one after the other. The lines are dealt so that friends who have spoken as often as each other never meet, but in a run of an hour one has spoken more.
- Whoever had died and looked on was told "Head for the water or the fire!" as the crabs left the nest, and said over their own head, on a beach they were no longer on, that it was a good time to leave. A captive in the guards' hands said it too.
- With the friend they watched out at sea, the tide and the raid of the cay left behind went on over the picture.
- "Papo's gone" was on the row for one second when a raid's warning took it, and never came back.
- A friend who came back "gives a hand" to somebody who had died in the meantime, and was asked for one by somebody back on their feet.
- Two crosses of one run had the same words on them, and so did both visits in the libreta.
- What a companion told one player in a talk was called out to the rest on the next cay in the very same words.
- A friend fished out the bottle and read its letter. The libretas of the others said "the wreck of the letter", and they knew at the sight of a pole whose it was.
- The line of a cay one lands on was wiped off the row of whoever is down or dead by the next page of any hint.

## What changes
- **Friends' words step round each other**: a line that is the last one some friend said is passed over.
- **Whoever died reads what is so and is told to do nothing**: that the crabs come, and not where to run; no word about the weather on a beach. A captive says what the weather is and nothing of leaving.
- **The clocks of a shore belong to whoever is watched there.**
- **A companion's death that lost the row before it could be read is said once more**, in the same words, or in those for the dead if the reader died meanwhile.
- **That a friend is back is worded for how the reader is as they read it**, with words of its own for the dead.
- **Each cross of a run has other words, and so has each visit to one.**
- **What was told in a talk is called out in another way**, where there is one.
- **A bottle read by a friend is news in other words**, and only whoever read the letter knows the pole.
- **The tide's hint and the cay's line on the row are alerts**, so a page of advice waits for them.

## Impact
- Specs: `ui-shell`, `creatures-ai`, `survival-meters`, `npcs-dialogue`, `crossing`, `weather-daynight`.
- Code: `VoiceTurns`, `MeterVoices`, `MateWatch`, `RaidWarning`, `WeatherWatch`, `FloodWatch`, `VariantWatch`, `RunHud`, `CoopSession.view_off_island`, `AnimoPlaces`, `Entierro`, `NpcTalk`, `BotellaKeeper`, `InlandSign`; words in `hud_text.tres`, `bottle_tuning.tres` and `duelo_lines.tres`.
- Nothing new is sent and no number of the simulation changes.
