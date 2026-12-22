# Design

## Decisions

- **D1 One reading of the food a tick.** `CreatureWorld` keeps the food nodes with the physics frame, the pick-ups' node, how many there are and the last one. Any of these changing reads them again, so food dropped or removed within a tick is seen by the next creature that asks. How much is left of each is asked every time.
- **D2 Distance first.** The nearest wins only if it passes every rule, so asking the distance first changes the order of the questions and not the answer. A tie still goes to the first on the ground.
- **Rejected: searching a few times a second.** It would be cheaper still, but a crab would walk on toward food already eaten, which is a change of behaviour.

## Measured

Same container, seed 1, headless, at 22:00, other probes running beside it:

| | before | after |
|---|---|---|
| reef 6, four players, mean frame | 26.4 ms | 16.6 ms |
| reef 6, four players, creatures a frame | 11.9 ms | 3.8 ms |
| coast cay, one player, mean frame | 15.0 ms | 6.8 ms |
| one land crab seeking food | 312 µs | 53 µs |
| one picúa milling (day) | 150 µs | 78 µs |

## Reference games

No mechanic is designed here, so Shattered Pixel Dungeon, Brogue CE, DCSS and Don't Starve Together were not consulted.
