## Why

`te-llevan-preso` and `se-ve-al-preso` keep the arrest in the picture from the rope to the launch's deck. Two readers then held the first of them against the game (2026-12-27) and found where that is not so for everybody: on a guest's screen, with a friend who was taken earlier, for whoever joins in the middle, and for whoever lies down or dead somewhere else.

## What Changes

- **The launch lies still on every screen.** While the captain talks, the launch that has somebody waited on the host's screen only. On a guest's it sailed 20 px on and jumped back, twice a second, its light and the captives on its deck with it.
- **It waits with a friend it took before, too.** With one friend already on its deck and the last free one lost some other way, it sailed off with them in the middle of the scene.
- **One rope.** A second soldier who walked past the captive on the way back to the boat got a rope of his own, and it followed him across the beach. And of two captives led in one file, one had both ropes and the other none.
- **Whoever joins in the middle sees them seated.** In the dinghy or on the deck, in the scene or while the others play on. They were drawn standing on the empty landing, or nowhere.
- **The view goes to the boat that has somebody.** Whoever was down far away looked at the place where they lay for the whole scene. With two launches the dead watched the one whose squad was still searching.
- **Nobody rides in the colours of a blow.** Bitten just before the haul, they sat on the deck unseen, white or red to the end.
- **Small ones.** Whoever is rowed away reads that a friend was taken with them. No arrow over the beach a friend who is down was rowed away from. What the dead say in the scene is read once.
- **Out over the near side.** With a second captive still in the dinghy, whoever was freed went lengthwise across them and out over its end. Whoever was freed unconscious stood up, stepped out with open eyes and then lay down in one frame: they are lifted out as they sat. And what is written over a captive who is down is over their head, and not on their face.
- **One way for the dinghy.** Whoever joined after the tide had turned could see it leave round the other end of the launch.
- **The rules say so.** "Taken captives" still hid whoever is taken, and "Words from out of view" gave a reason that was no longer true.

## Impact

- Specs: guardacostas-stealth ("Taken captives", "Capture staging", "The launch waits for the scene" modified, "Whoever the squad took is in its boat for every peer" new), art-pass ("One rope, to the soldier who leads", "Nobody sits in a guard's boat in the colours of a blow" new), ui-shell ("Words from out of view" modified). Two sentences of `te-llevan-preso` and five of `se-ve-al-preso`, which are not archived yet, are put right in their own files.
- Code: `PatrolRoute`, `PatrolView`, `CaptureScene`; `SquadLook`, `DinghyLook`, `PatrolLook`, `BoatRider`, `CaptiveLook`, `GroundLook`; `CaptureStage`, `BodyTells`, `SpeechBubble`, `InventoryStrip`.
- One rule changes, on the host: which boat waits for the scene. The rest is drawing. No number, message or line changes, and nothing new is sent. With one player offline: the rope, the blow, and the rest as it was.
