## Why

Two things in the film of 2026-12-27 (seventh pair of eyes, "golpe").

- An animal killed by a swing stood up in its dying picture in the frame of the press, two to three frames before the blade got there. A moray hidden in its hole popped whole out of the water, and the stroke came after.
- A crab that pinched beside its own nest took the coconut for one single frame: it sat on the player's face and was then nowhere.

## What Changes

- **An animal stays as it was until the stroke lands**, to the pixel: its picture, which way it looks, how low, how pale, how deep under the water, and what is over it (a warning, a net, its blood, what it had stolen). Then, in one frame, the flash, the spark and its fall.
- **What else told the death early waits too:** the bar over a boss, ants, sea urchins and nests, which leave only dust, and the leaves that had opened round an animal in the scrub, which shut over it at the press.
- **A shark's pass at sea** is kept as the pass drew it, and not as the hidden creature beside it.
- **A guest whose own screen showed the animal out of reach** sees the death with their blade, as everybody else does.
- **A death with no swing** (a trap, fire, a bite, blood) is seen at once, as before.
- **What a thief takes beside its nest flies all the way there.** The thief is home on the next tick, and the thing goes in after it, half in for a moment. The same when the thief was gone before this screen had drawn a frame of the theft.
- **A thief killed while the thing is still in the air** drops it with the blow, as it does with what it holds. What a blow frees is seen on its way to the ground in the frame in which it leaves the animal, and never a frame or more later.

## Impact

- Specs: art-pass ("A swing, then its blow", "A death is seen", "A theft is seen" modified), ui-shell ("A boss's bar arrives" modified).
- Code: `FallenLook`, `CreatureLook.seen()`, `CrossingSharks`, `CoopSession.draw_kill` and `show_swing`, `TakeFly`, `ThiefFly`, `CarriedLook`, `WorldItem`, `BossBar`, `GrowthView`, `SeeThrough`.
- Drawing only: no rule, number, message or line changes, and nothing more is sent. With one player offline the same.
