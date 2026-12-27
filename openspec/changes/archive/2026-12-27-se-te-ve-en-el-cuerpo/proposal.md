## Why

In the films of 2026-12-22 four finders played alone and in pairs and looked at every frame. What happens to a person was often not to be seen on the person. A crab took 12 health in four pinches and the body went on talking; a boa's squeezes showed once and then never again; a machete swept through the air with nobody behind it; a friend who went down over deep water lay on it as on a floor, with a gap between the head and the shoulders, and turned to the other side as the rope pulled; the hurricane carried somebody who pressed nothing and drew them walking; the person who gave a friend a drink stood with empty hands beside them; and the light a player carries went out in the frame of the death, before the dark had closed on them.

## What Changes

- **Every blow shows on the body**: the white, the flinch and the red edge come for a pinch of 2 or 3 and for a squeeze a second, and never for thirst, hunger, sun, cold, poison, a wound, fire or drowning. A blow no longer teaches the watch what is usual.
- **A blade is always in a hand**, for a body on its feet: somebody in the middle of a swing blinks white without going out of sight, and when the blow takes the body, the blade and its trail end in the same frame.
- **What who dies could see at night stays seen** until the dark has closed on them, but for a lamp in the hand, which goes out; where the others play on it goes down in steps over a second.
- **Who lies over water lies in it**: the water covers the legs, foam goes round them, they rise and sink slowly like a swimmer, and one splash is thrown up as they go down there. The same over sand that the tide covers.
- **The lying figure is whole**: no gap between the head and the shoulders for any body, hair, hat or shirt, and the fall ends with the head where the lying picture has it.
- **Who lies keeps the side they fell to** until they get up, and lies behind the feet of whoever drags them, who is drawn in front.
- **The catcher turns to what comes**, unless on the move, and a throw turns a thrower who is on their feet.
- **Giving is seen**: whoever feeds, waters or treats somebody, or hands them something, is turned to them with the thing held out, on a knee beside one who lies, for as long as the hold lasts, on every peer. What an animal gets at a press, or a companion at the end of a short hold, is seen held out for a moment.
- **The carrier's pose stays** while the rope pulls.
- **The wind is not a walk**: a body that presses nothing keeps its stand and its side while it is carried, feet apart, and a few grains of sand run off under it.
- **No bush grows over a floor**: nobody who stands on one or under a roof is covered by the tufts beside it.

Nothing here changes what happens to anybody. All of it is drawing, on each peer, from what it has; one small message is new (that a hold on somebody has begun or ended, or that something was handed over), because no other peer could know it.

## Capabilities

### Modified Capabilities

- `survival-meters`: "Hits and drains are told apart", "Hurt cue on the body".
- `art-pass`: "Player facing", "Player poses", "Lying pose", "The fall", "Body gestures", "A swing, then its blow", "What is won flies to the hands", "Food and drink are seen in the hand", "Cover over a crouched body", "What is dragged has weight", and three new requirements.
- `weather-daynight`: "Night darkness".

## Impact

- `game/scripts/ui/meter_watch.gd`, `hurt_cues.gd`, `hurt_cue_tuning.gd` and its `.tres`; `game/scenes/ui/meters_hud.gd` and `game/scripts/audio/company_sounds.gd` ask the same watch.
- `game/scenes/art/player_look.gd` and what it is made of under `game/scripts/art/`; `game/scenes/art/swing_arc.gd`; `game/scripts/light/night_darkness.gd`; `game/scenes/items/take_fly.gd`.
- `tools/art/poses.py` and the lying cells of the look sheets.
- A new node of the session, `Giving` (`game/scripts/net/giving.gd`), with three messages: `request_offer` to the host, `show_offer` and `show_handed` from it. `InventoryStrip`, `Feeding` and `CompanionKeeper` call it, and it is one of `IslandTravel.SESSION_NODES`. The net version changes with the messages.
- No save changes, no new words, no new asset.
