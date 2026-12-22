## Context

Each fault sits between capture, crossing and travel: a path that captures or carries a player without the others knowing.

## Decisions

- **D1. The ram uses the squad's path.** `Crossing.catch_all` hands its riders to `CaptureScene.on_rowed_out` before the crossing ends, so the island that loads lands them.
- **D2. A rider at sea still leaves secrets behind.** `SecretRules.lay_down_for_leaver` skips whoever left the island, so `CaptureRules.take` lays a rammed rider's secrets itself.
- **D3. The boarding rule lives in `RouteLauncher.riders`**, so the "se queda" preview agrees with the launch. A route with a guard radius keeps its captives.
- **D4. A wreck saved with no layout** is still known by its index.

## References

- This only restores rules already decided (guardacostas-capture, escape-routes, botella-al-mar); nothing is borrowed from or rejected in the reference games.
