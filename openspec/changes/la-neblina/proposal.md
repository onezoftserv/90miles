# Proposal

## Why

The design docs have promised fog since the start (GAME_DESIGN §5, BESTIARY "Weather as a threat"), and the patrols' rules already ask whether the weather takes their sight. No shipped weather ever did: only a test file. So the coast guard was never blind, and no morning looked different from another.

## What Changes

- A new weather, **Neblina** (`resources/weather/neblina.tres`): a bank that comes in at dawn or at nightfall and stays 2 minutes. 1 in 3 on the mangrove, 1 in 4 on the lighthouse and the shipwreck, 1 in 5 on the reef and the rocky key, 1 in 10 on the coast cay; never on the first sandbar, the storm key or the final approach.
- **On screen:** grey creeps in from the edges for 15 s, then only 8 tiles round the player are clear, then it lifts. The night darkens it and a fire lights it.
- **Ashore:** patrol boats, soldiers and searchlights see nobody and no launch. The far cay cannot be seen through binoculars, the carriers that need a clear sky do not come, the still and the drying rack get no sun, and a lookout shows nothing (it costs nothing and says why).
- **At sea:** the cutter's beam does not get through and a chase is lost. No shark finds a vessel launched in fog by chance, but blood may draw a second one. Rocks come out of the grey late.
- **Solo:** every rule is the same with one player offline, and all are tested so.

## Capabilities

### Modified Capabilities

- `weather-daynight`: the fog, and the fog on screen.
- `crossing`: fog at sea.
- `island-generation`: the lookout in the fog.

## Impact

`scenes/art/weather/fog_overlay.gd` (new), `weather_vfx.gd`, `crossing_plan.gd`, `crossing_cutter.gd`, `crossing_troll.gd`, `lookout.gd`, `rumbo_words.gd`, `destilador.gd`, `climate_state.gd`, tuning data. Tests: `test_la_neblina.gd` (1 player), one case in `test_el_faro_net.gd` (host and client).
