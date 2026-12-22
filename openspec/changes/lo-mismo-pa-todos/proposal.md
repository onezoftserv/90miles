# lo-mismo-pa-todos: every screen shows the same island

## Why

A co-op pass (2026-12-22) set a host, a client, a late joiner and a returning player side by side on each of the 16 island looks and compared what they hold, property by property. Most of it matched. Three things did not:

- On an island with a tide, a client worked out the patrol boat's lap from the ground with the tide on it, and the host from another moment of the tide. The boat and its searchlight were drawn several tiles from where the host had them (56 px on the mangrove).
- The promise's candle at the Virgen lit only on the host's screen.
- The lights' keeper was freed with the furniture on every trip, after it had rolled its dice from the run's seed. From island 2 on the smouldering scrub came from random dice.

## What Changes

- The patrol loop is built from the ground as built, never from the tide on it, on every peer and offline.
- The host tells the clients, and later joiners, that the promise's candle burns.
- The lights' keeper stays in the session from island to island.

## Impact

- Specs: guardacostas-stealth, coop-networking.
- Code: `PatrolLoop.build`, `GridTerrain.built`, `TideKeeper`, `AnimoPlaces`, `IslandTravel.SESSION_NODES`.
- Solo: the same boat lap at low and high tide, and seeded smoulder dice. No numbers change.
