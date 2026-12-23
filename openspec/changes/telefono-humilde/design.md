# Design

**Reference games.** Shattered Pixel Dungeon runs on very old phones because its world moves only when the player does; Brogue CE and DCSS likewise. Nothing in our notes on Don't Starve Together speaks of it. Borrowed: the idea that what nobody steers need not be worked out at full pace (D3). Rejected: a world that waits, because ours is real time.

**D1. Steps and pictures together.** With 30 pictures and 60 steps every picture shows two steps at once, and the first of them is never seen. Everything of the world already counts in seconds, because the night runs several times faster while the party sleeps, with far longer steps than these. Two counts were in steps (the taps that get a held player loose, and the rest after a long press) and are now scaled.

**D2. With friends, 30 too, told as 60.** Every copy draws the others by the number of their steps, a sixtieth of a second each: the host's things by the host's (`sin-brincos`), and each friend's walk by their own (`camina-parejo`). The first version kept a phone with friends at 60 for that, and the measure showed the price: hosting three on the last reef was four times the work of playing alone, more than a cheap phone has, and the world fell behind. So a phone counts two steps in each of its own (`HostClock.step_now`), and whoever has joined walks two and tells both (`PlayerNet._predict`). Their own figure is worked out as often as before; the animals, the weather and all the rest half as often. A computer counts one for each, as it did, and no message changes its shape.

**D2b. Asleep, what the night needs.** While everybody sleeps the world runs up to twenty times faster in steps of a tenth of a second (`el-sueno-cunde`), 200 of them a second. The frame leaves that number alone and lets a picture take eight steps, not four.

**D3. Untouched for six seconds.** Shorter, and a thought between two taps would change the pace; longer, and most of a wait is over. A thumb resting on the stick is a touch, and so is anything held on a gamepad. The change is not seen because nobody is steering: what trembles at an uneven pace is the player's own walk.

**D4. What only tells.** A list by name, not a rule for every node: what moves on the screen (people, creatures, birds, a speech bubble over a head) and what waits for a press is looked at in every picture. A test reads the listed scripts and fails if one of them starts to ask for a button. Each hears of the two pictures' time at once, so nothing it counts goes slower.

**D4b. What is not drawn again.** A label told its colour once more, the same one, measures and draws its words anew; so did fifteen of them in every picture. A sprite hidden and shown in one breath is drawn anew, and so was every palm. Rings with a smooth edge, which the glass's buttons are, cost the most of all. Each of these now asks whether anything changed, and whoever has nothing to show wipes itself once. `test_telefono_humilde.gd` counts the drawings.

**D5. Rejected: fewer creatures, or no night light, on a weak phone.** The same seed must be the same island for everybody.

**D6. A measure by the phone itself.** An emulated phone draws with a computer's processor, so its pictures a second say nothing. The copy made to be tried asks Android how long the game's own thread worked for each picture, which says how much is left even where the pace is held at 30, and what the battery gives. It plays in a profile of its own that is erased after.

**Solo.** Everything here is for 1 player first, and holds with friends as well.
