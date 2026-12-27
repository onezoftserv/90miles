## Why

The owner asked for a full pass over the art, each thing by itself (2026-12-22). Fire is the heart of the camp at night and the sign that gives a party away by day, and in the running game it says neither. The night's tint darkens the flame like a rock, so the brightest thing at night is the sand round it. A fire in its last minute burns like a new one, takes wood without a sign, and goes out between two frames. A lit fire has no smoke, though the patrol comes for it, and scrub on fire is five grey squares. A lamp in the hand is a mark over the head. Every light in the game snaps on and off. The pot boils cold, the power cut is a light that is not there any more, and all the windows of a village light on the same frame.

## What Changes

- **Flames are the brightest thing on the screen.** A camp fire, the raft's stove, a torch, a chismosa, a flare, a bulb and a candle are drawn in their own colours whatever the night is.
- **A fire says how it burns.** It catches, burns in an uneven beat, sinks low in its last minute, leaps with sparks at the wood it is fed, is beaten down by a squall, and goes out with a puff and embers that die one by one. A fogatica leaves a burnt place for a moment.
- **Smoke tells the truth.** One column of puffs for every fire, flare, engine and pot. It rises, grows, leans with the wind the palms lean in, and breaks up. It is tall on exactly the cells and hours where the patrol's rule sees a fire's smoke, and a short wisp everywhere else.
- **Lights come up and die down** over a moment, in hard steps, and a flame's pool wavers. Who is seen and where it is dark change on the frame they always did.
- **A light is in the hand**, on the side faced, its flame blown back by the walk and the wind. Set down, it burns on where it lies. A flare flies from the hand, burns with red smoke and leaves its stick.
- **What cooks shows its heat**: flames round the pot, bubbles and steam; a wisp from a roast and a hop when it is done; the still's drop falls; what hangs to dry swings.
- **The power cut is a moment**: the plant coughs three times into life and shakes; cut, its light browns out, stutters and closes in; then black smoke.
- **Somebody is home**: the houses light one after another, their lamps breathe, and now and then somebody passes behind the glass.

## Impact

- Specs: art-pass (ten requirements added; "Firelight at night", "Somebody's home" and "What a bolt leaves at sea" modified), crossing ("False lights" modified), content-data ("A generator's words and switches" modified).
- Code: `FireLook`, `FireLife`, `FireOut`, `SmokeColumn`, `SmokeTell`, `LightEase`, `NightEase`, `HeldLight`, `LaidLight`, `FlareLook`, `PotBoil`, `RoastSmoke`, `StillDrip`, `GeneratorLook`, `FlameOver`, `FlameMask`, `CandleFlame`, `LineSwing`, `CandelaArt`; short edits in `StructureLook`, `LightKeeper`, `LightSpot`, `LightLook`, `NightDarkness`, `SmoulderPatch`, `Generator`, `Caldero`, `Asador`, `Destilador`, `Tendedero`, `StovePoint`, `WindowLights`, `PromisePoint`, `CrossingStrikeLook` and `FalseShoreView`. Pictures: `tools/art/candela.py` and `candela.txt`.
- Nothing new is sent between peers: a fire's `lit` and `low`, the lights' marks and the generator's news were sent already.
- Drawing only: nothing here lights, hides or calls anybody, or changes a time, a roll or a rule.
