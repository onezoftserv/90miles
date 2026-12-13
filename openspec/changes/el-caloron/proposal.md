# Proposal: el-caloron

## Why

The bestiary's heat dome (*el calorón*) is one of the weather events still unbuilt, and the reefs, where the still, the rain catcher and the shade pit finally matter, have only the calm, the trade wind and the squall. The weather data has had a thirst factor (`thirst_drain_mult`) since content-batch-7 that nothing reads.

## What changes

- A new sky state, `caloron` ("Calorón" / "Heat dome"): a clear, windless reef morning (about 1 in 11), heat rising as in the calm, binoculars glaring, and thirst running twice as fast by day out of the water, in the shade too.
- The weather's `thirst_drain_mult` gets its reader: the sky writes it into the climate, the player's meter context carries it, and the thirst rule multiplies by it out of the water by day.
- A weather may carry a start line (`WeatherData.start_line`): each player says it once when that weather starts (`WeatherWatch` on the run HUD). The heat dome is the first to have one.

## Out of scope

- "Three days": the reef stay is bounded by the norte (`el-norte`), so the heat dome lasts until the next phase roll.
- King tide, waterspout, sargassum and lightning.
