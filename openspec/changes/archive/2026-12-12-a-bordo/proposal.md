# Proposal: a-bordo

## Why

Today's companion changes (`papo`, `dayana`, `el-chino`) and `el-guardacostas` left three gaps:

- **Companions vanish at sea.** A companion who boards has no body during the crossing, so its badge hides and nothing on the deck shows it is there (papo design "Risks", tasks 6.1).
- **A launch can strand a companion with no warning.** A route started far from a companion leaves it behind, and nothing says so before the hold (papo tasks 6.3, its "A future HUD line could warn").
- **The cutter has no art.** It is drawn as grey rectangles in code (el-guardacostas D9, tasks 4.1).

## What Changes

- **Companions drawn aboard** (`CrossingCompanionsLook`, a drawing child `Companions` of every crossing):
  - Each companion that boarded with the crossing's riders is drawn in its composed look (`NpcLookData.pose_frame_of`): seated (`crouch_down`) on an intact shared deck, clear of the riders' spots.
  - On a swimmers' route, a board route or a broken deck it swims beside the riders (`swim_down`), cut at the water line like a swimming player.
  - Every peer draws it from the record the host already sends (`CompanionKeeper.aboard_with`, by riders). Nothing new travels on the network.
  - Its meters still wait at sea (decided in design.md).
- **The launch warns who stays** (`InteractPrompt.companion_lines`, `CompanionKeeper.staying`):
  - A raft's launch prompt, and the prompt of a carrier ready to ride, add one line naming each joined companion the launch would leave on the island: "Papo se queda", "Papo y Dayana se quedan", or "Se quedan 3 compañeros".
  - A companion stays when it stands beyond the boarding radius or the vessel has no room for it, by the same rule `board` uses.
  - The words are HUD text data (`companion_stays`, `companions_stay`, `companions_stay_count`).
- **The cutter's sprite** (`tools/art/fixes/creatures/cutter.png` through `creatures.py` → `assets/art/creatures/cutter.png`, `cutter_frames.tres`, `GuardacostasArt.cutter_*`):
  - Four 96x48 frames, side-on, bow toward the vessel. `CrossingCutterLook` picks each frame from the phase and the crossing clock.
  - The searchlight is still drawn in code: a cone from the lens pixel, then the band down the sea.
  - The drawn rectangles are gone, with no fallback (the patrol launch keeps none either).

## Solo

One offline player:

- sees "Papo se queda" on the wreck's launch prompt while Papo stands far from it, and no line once he stands beside it;
- launches with him and sees him seated on the launch's deck for the whole crossing, his thirst unchanged;
- launched from far, sees him left behind and nobody drawn aboard.

`test_a_bordo_solo.gd` plays this through the real shell. `test_a_bordo.gd` holds the pure parts: the cutter sheet and its frame picks, the look's seats and swimmers, and the stay line. `test_a_bordo_net.gd` checks the warning on a client and the companion drawn aboard on host and client.

## Out of scope

- A badge for companions at sea, or meters that run at sea.
- The cutter's engine and loudhailer sounds (now el-guardacostas 4.4, still open).
- A companion swimming with its own position or AI at sea. The drawing is placed relative to the deck.
- Refusing a launch that leaves a companion. The line warns; the hold still launches.
