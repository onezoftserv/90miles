## Why

At night the dark is cut away behind each speech bubble, so its words read. Since the night falls little by little and the plates are cut out for whoever speaks, two slips show in play: when a line ends its plate fades for a quarter of a second while the dark stays cut away, so every line said at night closes with a small window of daylight; and the first picture of a line is dark, because the dark looks at the bubbles before they are in their places.

And at sea the coast guard's searchlight showed as a string of round pools down its beam, not as a beam.

## What Changes

- The dark closes behind a line as the line fades.
- The dark is worked out after everything has moved in the frame.
- The searchlight clears the dark in one even band.

## Capabilities

### Modified Capabilities
- `weather-daynight`: the night closes with the line; the searchlight's band is even.

## Impact

`night_darkness.gd` and its shader (32 lights at once instead of 24), one number in `light_tuning.tres`. Drawing only, on each peer's own screen; nothing on the wire.
