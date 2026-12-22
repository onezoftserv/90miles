## The cause

`Oficio.tick` paid the manía's energy through `SurvivalMeters.add`, a sixtieth of a point or less every step. `add` treats every loss of energy as energy spent (`spend_energy`), and energy spent starts the breather's 5 s wait again. A wait that starts again every step never ends, so the Ex-militar (1 energy a minute) and El Recomendado (0.4) had no breather at all. Everybody else's manía wears another meter.

## Measured

30 s of standing still ashore from energy 0, one offline player: Pescador 12.6, Ex-militar and El Recomendado 0.0. With the change all three end between 11.5 and 12.6, the Ex-militar lowest.

Run bot, careful play (`--policies=attentive --sight=11 --oficio=<id>`), alone, seeds 1 to 40, both sides on `0d14fdc7`:

| | landed before | landed after | died on island 1 before | after |
| --- | --- | --- | --- | --- |
| Ex-militar | 0 of 40 | 18 of 40 | 39 | 0 |
| El Recomendado | 0 of 40 | 21 of 40 | 26 | 4 |

Every one of the 80 runs before died of thirst: with energy at 0 and nothing eaten the bot rests, as a careful player would, and the rest never came. A person who ate, slept or took a siesta got energy that way, so for them it was worse than for the others and not always the end. The novice's and the four-player numbers, and the Pescador's on the same tree, are in the pull request.

Nothing changes for any other oficio, so the difficulty numbers measured with the bot's own Pescador (PR 525) stand.

## Decisions

- **D1. Wear is not an effort.** `SurvivalMeters.wear` takes a meter down without starting the wait again. `add` keeps its meaning for what the player does or suffers at once (work, a stroke, a food's cost).
- **D2. The amounts stay.** The manía still takes 1 and 0.4 a minute, a breather gives 30 a minute. An Ex-militar gets half a point less out of 30 s than a Pescador, which is what the manía says it does.
- **D3. The mosquitoes' cloud stays as it is.** Its half point a second goes through `add`, so nobody catches their breath inside it. That is a rule of the cloud ("get out"), it ends 5 s after leaving, and it is the same for every oficio.
- **D4. The bot can play any oficio.** The bot only ever played a Pescador, so no number we had could show this. `--oficio=<background id>` is for whoever measures next.

## References

This mends a rule already decided (`el-respiro`, `oficio-cierto`) and designs no new mechanic, so nothing is borrowed from the reference games. `reference/` is not cloned in this checkout, so none of their files was read for it.
