# So they see you (`que-te-vean`)

## Why

The same count of whole runs as `cada-cosa-sirve` put two items at the top of what earns no place:

- **The mirror** lies on the coast cay in every run and nothing read it as a signal. Its card said it would be useful "when there are boats". `docs/GAME_DESIGN.md` always had it: "Signal a fishing boat: fire or mirror at the right hour".
- **The conch horn** made a noise that drew the guard and that no player could hear.

## What changes

- The fishing boat also passes at noon. By day a mirror and a clear sky are the signal, as a fire is at night. Its chance to stop is the same.
- Hailing it with the horn in hand blows the horn and makes it stop for sure. The guard and the creatures hear it too.
- The horn has a sound, heard by every player near.
- A refused hail says what the present hour asks for; the chain hints and the cards say it beforehand.

## Impact

- Specs: escape-routes, audio.
- Code: `RouteData.hail_item_id`, `IslandRoutes`, `RouteRefusal`; the rest is data. One generated sound, `guamo`.
- One player: all of it works alone. In a party any one player hails for all.
- The run bot does not take this route, so its bands do not move.
