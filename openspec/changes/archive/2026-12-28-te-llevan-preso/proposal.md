## Why

Eight players filmed the real game (2026-12-23). The arrest is the most important moment of the guard's islands and a new player's first loss, and it was the worst shown of all. In the frame of the catch the player was gone and a soldier stood in their place; three soldiers walked back to the dinghy leading nobody, stood on one another in it, rowed off with nobody aboard, and the launch sailed on. The camera, a child of the body that the host sets down in the dinghy, cut to 12 seconds of plain sea while the captain talked. A friend who was taken went out like a lamp in the beached boat, and the boat itself was a see-through hole round whoever sat in it. "I disappeared", never "they took me".

## What Changes

- **They take you**: on an island everybody who is caught stays in the picture while `la_captura` plays: led on the rope to the dinghy, seated in it, rowed to the launch and seated on its deck while the captain talks. They are out of play from the first frame, as before.
- **The boat waits**: the launch that has them lies there for as long as the scene talks.
- **The camera holds a place of the world**, not a distance from a body: it goes with a captive who is far from the boat and stays with the boat once they are there. Nothing that happens to the body moves it.
- **A friend who is taken** stays in the dinghy until it is at the launch, and then sits on its deck. Only then does the taken player's own view turn to a friend, with the short fade of a journey.
- **Whoever is in a boat is drawn in it**, over the hull and behind its near side, never in a hole: captives, soldiers at the boat, the swimmer hauled aboard, who is lifted over the side and sits.
- **The soldiers walk to their places round the boat**, haul it with the bow where it lay, and get in one after another, the way they came out, backwards.
- **The launch comes in from the open sea and goes out to it**, its light with it, at both ends of its lap and when a squall sends it home. The dinghy is let down beside it and taken up again.
- **Soldiers and whoever they lead stand in water** as everybody does: sunk to its depth, with no shadow on it.
- **A second capture on one visit** ends in the dark of a short fade and opens on the party standing on its beach.

## Impact

- Specs: guardacostas-stealth ("Capture staging" modified; "The arrest is seen to its end", "The launch waits for the scene" added), art-pass ("Captives are led on their feet", "The squad comes ashore in its boat" modified; "Whoever is in a guard's boat sits in it", "The launch comes from the open sea", "Soldiers stand in the water they are in" added), ui-shell ("Spectating a teammate" modified).
- Code: two new drawing classes (`BoatRider`, `Wading`); `CaptureScene`, `CaptureStage`, `IslandArrival`, `PatrolRoute`, `CaptiveLook`, `SoldierLife`, `PatrolLook`, `SquadLook`, `DinghyLook`, `DinghyCrew`; a few lines in `PlayerBody`, `BodyWater`, `SeeThrough`, `NearSide`, `BoatAfloat`, `SpectateView`, `Creature`, `MeterVoices`, `SpeechBubble`, `NameTag` and `TeammatePointers`; six new fields of `GuardacostasArt`.
- One rule of the host's changes, for a boat nobody can meet: while the scene plays, the launch that took the party does not sail on. Nothing new is sent. No text, no number a player feels and no save changes.
