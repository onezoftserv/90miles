# Design: ruido-limpio

## Context

`CreatureSounds._on_node_added` hears a `SwingArc`, `DeathPuff` or `BuildPuff` as it enters the session, and defers `_on_drawn(node: Node)` one call so the drawing's place is set first (a death puff is placed just after it is added). A drawing freed in that frame, for example a swing whose wielder is freed at once, reaches `_on_drawn` as a freed instance. Godot checks a typed argument before the body runs, so the `is_instance_valid` guard inside never got the chance.

## Decisions

- **A weak reference, not an untyped argument.** `weakref(node)` goes through the deferred call and `get_ref()` reads null once the drawing is gone, so the body keeps its type and its guard. An untyped `Variant` argument would also pass, but would leave every later read of it untyped.
- **Nothing else moves.** The cue still waits the same one deferred call, and plays what it played.

## Reference games

No game mechanic changes, so nothing is borrowed or rejected from Shattered Pixel Dungeon, Brogue CE, DCSS or Don't Starve Together.

## Risks

None found: the only caller is the node-added handler.
