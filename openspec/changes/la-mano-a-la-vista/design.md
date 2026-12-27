# Design: la-mano-a-la-vista

## Context

A figure is 9 px wide in the face and an item's picture is 16 x 16. Two players hand things over from 24 px apart and less, and side by side they often stand one tile, 16 px, from each other. So there is less room between two faces than a coconut needs. All numbers below were read off the shipped pictures, and looked at in sheets of film three times as large as the game: a coconut, a serum and a fish, at 16, 18, 20 and 24 px apart, on the ground, wading and swimming.

## Reference games

- **Brogue CE** (`throwItem` in `Items.c`): the thing is drawn cell by cell and the loop ends as it gets to a cell with somebody in it, before that cell is drawn. So it never covers whoever it comes to. Borrowed: that idea. It ends short of them, at the hand that is put out.
- **Shattered Pixel Dungeon** (`sprites/MissileSprite.java`: `reset`, `setup`; `sprites/HeroSprite.java`: `operate`): a thrown thing goes whole from the middle of one figure to the middle of the other. Rejected: that is the fault we had. A hero has one animation, `operate`, for all that is used, and nothing in the hand while it plays. Rejected for whoever holds something out.
- **Don't Starve Together** (our notes from its wiki, `docs/REFERENCE_DST.md`): they say nothing of how a gift between two players is drawn. Nothing borrowed.
- **DCSS** has no figure that hands another a thing on the map. Nothing to read.

## Decisions

- **D1. `OfferLook.reach` says where the hand gets to** for somebody who is `toward` from the body, and the picture (`_shown[4]`) and the flight (`hand_of`) read the same place. `point` stays the answer for somebody who is as far as an arm.
  - Beside the body the middle of the thing is no nearer to the taker's middle than 10 px and no nearer to the giver's than 8 px (`MEET_PX`, `CLOSE_PX`). At one tile it is right between the two, and 2 px lower than at arm's length. For whoever lies on the ground nothing changes: it is held over them.
  - Of a swimmer only the head is out, and the eyes are right over the water line. Over that line there was no place that left them clear, so it is held over the eyes instead (`OVER_EYES_Y`), and still never in the water.
- **D2. The way there is lower and small sooner** (`TakeFly`). It ends in the near hand 4 px lower than before (`NEAR_HAND`), dips 2 px on its way instead of rising 2 px, and is half as big from half of its way on. Beside a swimmer it ends before the face and over the line (`WET_HAND`, `DEEP_HAND_Y`), and does not dip into the water. Rejected: drawing it half as big from the start. It would jump from whole to half in the frame in which the hand lets go. Rejected: drawing it behind the taker, where it would vanish instead of arriving.
- **D3. What is so, and what isn't.** From one tile apart on, on dry ground and with only the heads out of the water, the eyes of both stay in sight but for one single pixel of an eye in one frame of a coconut at 16 px. Nearer than a tile, and with the water up to the chest, a part of a face is covered for some frames: there the head, the water line and the thing want the same few pixels. The requirement says so. It used to say "over neither's face", which no version did.
- **D4. Upwards it is held beside the head**, 9 px from the middle, on the side on which the other stands, and on the right when they are straight above. It is behind the body still (`z_index`), so that the hand is before the thing, but more than half of it is past the head and the hair. The flight goes by on that side (`TakeFly._aside`), into the hand on that side.
- **D5. A hold is stronger than what comes.** `BodyGesture.TAKE` turned the body to where the thing came from, from a hand and from a throw, and a cup that was drunk played `USE`, which hides what the hands hold. While `hands.offered.gift` is there, the first turns the body to the one the gift is for and the second isn't played. The kick of the body for a drink stays. `look_for`, which turns whoever a throw comes to as it leaves, needed nothing: the hold turns them back before the frame is drawn. So the rule "What is thrown to somebody finds them already turned to it" has one exception more.
- **D6. Crawling.** `holds_out` took a standing and a crouched body. With no energy left the pose is `CRAWL`, whose pictures are those of the crouch, and `Giving` and the host let such a player give. So it holds the thing out as low as a crouched one.
- **D7. A thrown cup.** The host knows whether a cup was handed or thrown, and the others can't: two who run are further apart on one screen than on the other, so a distance would tell them wrongly near the limit. The message `show_sipped` says it (`thrown`, one bool). The throw is then drawn by the same two helpers as `show_tossed`: `_swing_at` and `_draw_caught`. Nobody calls out, as before (`coop-networking`: nobody calls "¡Ahí te va!" for a cup). `hand_over` still takes the time and height of the way when the two are more than 24 px apart: that is somebody who ran on while the message was under way.
- **D8. One tube.** `_draw_tube` read the held slot, and while the tube is held out it is still in that slot. Now the last one there, held out to a player, is not drawn round them. On the host the bag is empty as the flight begins. On a guest's screen it is empty only some frames later, when `BagSync` has told it, so `let_go_of` keeps it away for that moment. Whoever has a second tube in the same slot keeps swimming in it.

## Alone

With exactly 1 player, offline, there is nobody to hand anything to but a companion or an animal. D1, D4, D5 and D6 hold for what they are given: it is seen beside the head when they stand above, from a crawl, and while something comes. There is no flight, no throw and no second tube.

## Order

`de-mano-a-mano` and `que-se-vea-el-pescao` carry the same two requirements and are not archived yet. This change starts from their newest text, so it has to be archived after both.
