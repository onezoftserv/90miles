# Proposal

## Why

The 2026-12-22 art review found two things on the crossing that never got a picture, and one that shows everywhere:

- **The waterspout is a stack of grey rectangles** with six white squares round its foot. It is the worst thing the Strait can throw at a raft (60 of its integrity), and it looks like a placeholder.
- **The sargassum is a dotted line of brown boxes.**
- **A long spoken line opens with empty rows on top** of its bubble, up to four of them, so it covers more of the sea than it needs and looks broken.

## What Changes

- The waterspout is a twisting column drawn by hand, dark on one side, with a ring of spray at its foot as wide as the lane it hits. It turns as it comes. North of the deck it stands behind the vessel; once it is past, it stands before it.
- The sargassum is two floating mats drawn by hand, each as wide as its lane, that rock on the water. Two in a row are not the same one.
- A speech bubble is as tall as its words, from its first frame, and grows upwards off its speaker.

## Capabilities

### Modified Capabilities

- `art-pass`: two requirements are added.

## Impact

`crossing_art.gd` (`drift_look`), `crossing_hazards.gd` (its two rectangle painters go), `speech_bubble.gd`, two pictures through `tools/art/mood.py`. No change to the simulation, the net or the run bot. Tests in `test_la_mar_dibujada.gd` (one offline player).
