## Why

Whoever is down lay as a turned body with their head standing upright at its end: on the sand it showed a face from the front at the height of the ground. Five automated readers were given that picture alone, with no word of what it was (2026-12-27). They saw heads that stick out of the sand, people buried up to the eyes, and one who compared it with the drawing below set it "clearly last". It is the picture of the worst moment of a run, of the friend one runs to, and of every companion who dies.

## What Changes

- **Whoever lies, lies on their back**: the whole standing figure turned on its side along the ground, face and all, for all four bodies and every outfit, head, hat and thing they carry. Nothing of the figure is left out, so there is no join between head and shoulders to show.
- **It rests on the ground**: the neck bends a pixel at a time, so that the head is lower than the chest, and the far foot is a little apart from the near one. A breath lifts the chest alone.
- **The dead have their eyes shut**, drawn in their new place.
- **The shadow** is wider than the figure and shows along its whole near side (29×7 in place of 23×5).
- **In water** the line crosses the figure by the same three steps as before, set to where head, chest and legs are now: both eyes stay above it.
- **Beside a raft or a boat** they lie off its side, the whole of them. Their head and foam lay over the hull, and one who died there was drawn up on the deck.
- **A companion who dies in water** lies in it as a player does, and not dry on the sea over a shadow.
- **The pit of a grave** over a companion who died ashore is dug beside them and not under their head or their feet.
- **A companion washed up ashore** lies in their open grave as any dead companion does, with their eyes shut.

## Impact

- Specs: art-pass ("Lying pose", "Whoever lies over water lies in it" and "The grave's look" modified).
- Tools: the lying rules of `tools/art/poses.py`; every sheet of `characters/parts/` built again by `compose.py --lying` and `companions.py`, its lying cells alone.
- Code, drawing only: `PlayerPose` (3 px lower, where the fall ends), `LookComposer` (where a name stands over who lies), `LyingWater`, `player_look.gdshader`, `DropShadow.Size.BODY`, `CompanionLook`, `Sepultura`, `CrossingRide` (where whoever lies beside a hull is drawn).
- `docs/v2/art/`: the lying cells of its people, the boards that show them, and the pages of the two things somebody sleeps on.
- No rule, number a player feels, text, message between peers or save changes.
