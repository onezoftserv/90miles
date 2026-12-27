## Why

A press that does nothing is the one the player most needs to hear, and most of them are silent. Whoever wants to set up a still on the tide's sand reads why not, if they take their eyes off their feet. Whoever presses at an empty well, at a lamp with no oil or at a drying line with nothing on it gets no answer at all, and presses again. A dead friend asks for a warning too soon, and cannot tell whether the host heard them.

The body has the same trouble with time. In the water of a crossing the row says "¡Súbete ya, que sin fuerza te ahogas!" eight seconds before the strength is gone, and what one hears then is a yawn. Thirst, the meter that kills fastest, has the only warning of the body that is not written for whoever cannot hear, and the only one that waits for no other. A friend who drinks from one's hand makes the noise of a thing changing hands. And a host who calls a friend's house for three minutes, and looks away, is told nothing when nobody answers.

## What Changes

- **A press that gets a no hears a no.** `refuse`, once a second at most: where the row at the bottom says why the ground or the water will not have it, and where the thing beside the player only says what it lacks or waits for. A choice of a place that asks for what the player has not got says no as well, and so does an ask to a trader with nothing in hand. Those two are windows, and answer each press as every menu does.
- **What the dead, and whoever waits on the next shore, ask for and do not get is a soft no**, to them alone, and so are a crab's claws that go up at nothing.
- **Eight seconds from drowning the player is out of breath**, once each time they are in the water, as the row says so, and before any warning that waits its turn. Nobody yawns in the water of a crossing.
- **Thirst is a dry mouth**: two clicks of a dry tongue, a breath and the voice that says uh oh. It is written, "Boca seca", and it waits its turn among the other warnings.
- **A drink from a friend's hand is a swallow**, when the cup gets there, softer for whoever looks on. One thrown from further off leaves the hand first.
- **"Nadie contesta" is heard**, once, as the window writes it: the friend called last has not answered for three minutes.
- **A rest that says nothing makes no sound.**

One sound of the bank gets a new recipe (`thirst_low`); every other one is there already.

## Impact

- Specs: `audio`; nine older requirements there are brought up to date. "Trouble is heard before it is read" starts from the text of `cada-cosa-a-su-hora`, "A no to lying down is heard" from that of `con-el-corazon-en-la-boca`, and "Bodies and heavy things are heard" and "A screen answers" from that of `quien-toca-se-oye`. None of the three is archived yet, and all go to the archive before this one, in that order. The rest start from `openspec/specs/`.
- Code: `HandSounds`, `AlarmSounds`, `RunSounds`, `ToldGains` and their tunings; one local signal each in `RunHud` and `AnimaControl`; one public function each in `InteractPrompt` (`only_waits`) and `ThresholdCue` (`arm`); a line or two in `InviteScreen`, `SetPiecePanel`, `TradePanel`, `RestKeeper` and `GameShell`. `SoundBank` loses `thirst_low_at` and `thirst_rearm_above`: they are in `AlarmSoundTuning` now. Nothing in the simulation, the saves or the network changes.
