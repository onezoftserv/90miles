# Design: la-cuenta-da

## Decisions

- **D1. One count, by the rest's own rules.** The offer had been worked out by formulas beside those rules, and each of three reviews found a case the formulas had wrong, by up to 50 points: hunger, a sunk Ánimo, a short wound, a background that empties its own stomach. `RestForecast` reads every rate where it lives (`SurvivalRules`, the tuning, `Oficio.wear_per_s`, what still runs on the body) and goes from one change of pace to the next, a handful of steps for a whole night, so an offer can ask every frame.
- **D2. The test sleeps for real.** Over a hundred random nights and siestas are slept by the game's own rules and compared with what the offer said. A new drain, a new course, a new end of a rest that the forecast does not know turns it red.
- **D3. What is left out, and why.** A healer in the company can only make it better, and a cloud of insects drifts on. A companion who shakes everybody awake (`te-sacude`) is not foreseen: whoever lies down again is paid the rest. A medal that would stand a starving sleeper up is not counted: "Salud -10 de hambre" is all they have, and a number that hid it would hide what the night costs.
- **D4. In doubt, the worst.** Where a client does not know a rate it takes the worst, and where it does not know which end is the worst (a Sed that runs out sooner gives less; one that lasts may see the stomach empty) it counts both.
- **D5. The largest cause by what it takes, not by how it sounds.** Out in the hurricane with no Sed left it is thirst (2 a second) and not the wind (0.5), or somebody under a roof would go on dying with the word gone. A song gives three to nine times what a fire or a friend does, so beside both it is the song.
- **D6. Sea water is told by its effect.** Only the host knows how much salt is left in a body. When Sed falls clearly faster than all that is known accounts for, what is left is the salt. A rate remembers three seconds, so the word waits for longer than that, or it would be said of whoever has just left the sun; a poison's waits with it.
- **D7. An arrow for whatever has a word.** One friend down takes less Ánimo than a night alone, and one fire at noon less than half of what the sun gives: both had a word and no arrow to say it beside. The thresholds of those two arrows follow the smaller cause.
- **D8. Sed's arrows are measured against the rest of who is shown.** Alone in a run the rest is 0.12 a second and two arrows began at 0.135; they hold down to 0.9 of that, 0.1215, and the Mecánico rests at 0.13. The thresholds now follow `MeterContext.lone`, asked with every look at the body, since somebody may join. Rejected: a looser hold, which would let the arrows of a job flicker again (`flecha-firme`).
- **Solo.** Nearly all of it is one player's, offline, and tested so. What only a party has (a friend down, a client's doubt, a song heard from afar) says the same or less on a friend's screen.

## Reference games

- **Don't Starve Together** (wiki: *Sleeping*, *Tent*): what a sleep gives and takes is shown while it goes on. Borrowed already in `al-despertar`; a promise before the sleep is ours, so it has to hold.
- **Shattered Pixel Dungeon** (`Hero.rest`), **Brogue CE** (`autoRest` in `Time.c`), **DCSS** (`_do_rest()` in `main.cc`): resting stops at the first thing that changes. The same idea, used to look ahead: the count goes from one change to the next.

From our earlier changes' notes and from memory; their sources were not read again for this one.
