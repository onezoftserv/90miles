# Proposal

## Why

A second look at the 2026-12-22 art review, for what is still made of rectangles, found two more:

- **The big swell is a straight dashed line.** It is the most violent thing on a calm crossing: it shoves the raft and throws everybody who is not holding on into the water. What comes at them looks like a road marking.
- **The trail the machete cuts through the mangrove is a row of faint squares.** On the redrawn mangrove (`monte-adentro`) it can hardly be found again, and finding it again is what it is for: it is waded at 0.8 of a walk and not at half.

## What Changes

- The swell is a breaking wave down the whole sea: foam behind it, a lit lip with teeth, a dark face the way it goes. It lands at the deck when it did before; then, new, it rolls on under the raft for 1.8 s and dies away.
- The trail is one path of trodden mud with cut stems along it. It turns corners, meets itself at crossings and ends where the cutting ended.

## Capabilities

### Modified Capabilities

- `art-pass`: two requirements are added.

## Impact

`golpe_de_mar.png` and `trocha.png` (own work), `crossing_swell_look.gd`, `trocha_keeper.gd` (drawing only), and one texture in place of two colours in `trocha_tuning.tres`. When the swell lands, whom it throws, which cells are cut and how fast they are waded are the same. Tests in `test_el_golpe_dibujado.gd` (one offline player).
