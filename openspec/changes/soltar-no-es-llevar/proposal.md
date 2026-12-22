> v2. Fifth of the daily's ten changes (`docs/v2/README.md` has the order). Needs `que-viaje-es`. Small. Written on 2026-12-22 against main `5f42786b`; check the file names again before starting.

## Why

Today a Médico or a Maestro with good Ánimo who is caught talks Rodríguez into leaving the whole party on **the next island**, with everything they hold and nothing built, crossed or paid. So does Marisol aboard, and so does Caridad's letter. In a normal run that is a stroke of luck and a good story.

In a daily it is up to 18 miles for free, and miles are what the day is about. On the day that deals a Médico, the best plan would be to get caught.

There is a small lie to mend on the way: on the last island Rodríguez already leaves the party where it was, and still says "Te dejo en el próximo cayo".

## What Changes

- **In a daily, and in a daily played again, being let go does not carry you.** Rodríguez lets the party go with everything it holds, on the cay beside him: the one where it was caught or, at sea, the one it had just left.
- **The plea is still worth having.** Whoever fails goes back one more island and loses the matches. Whoever passes keeps the island and the matches.
- **He says why**, and it is the reason everything stops here: «Pero te bajo en este cayo de aquí al lao, que el petróleo 'tá contao. Y yo no te vi.» / "But you get off at this cay right here: the fuel's rationed. And I never saw you."
- **On the last island of any run he says the same**, because there it was already so.
- **A normal run and a clave do not change** in anything else.
- **Solo:** the same, offline; it is where it matters most, since the lone player's oficio is the whole party's.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `guardacostas-stealth`: MODIFIED "Release at the next island".

## Impact

- Changed: `game/scripts/run/run_kind.gd` (`carries_on`), `scripts/stealth/capture_scene.gd` (about 15 lines), `scripts/levels/island_travel.gd` (three callables in `setup`), `resources/dialogue/beat_la_captura.tres` (five lines and their conditions), `docs/GAME_DESIGN.md` §9.
- About 370 lines: 40 of code, 40 of texts, 190 of tests, 100 of documents.
