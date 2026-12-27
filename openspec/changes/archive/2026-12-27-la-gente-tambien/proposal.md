## Why

The owner asked for a full pass over the art, each thing by itself (2026-12-22). `la-gente-se-mueve` gave the players' bodies their gestures. Everybody else stayed as they were: a companion slid over the sand as one picture seen from the front, a neighbour was a photograph that looked at nobody, two companions stood on the same pixel, and those aboard a raft sat through a swell like statues. A soldier who saw you ran with the legs of a walk and gave no sign. His squad came in an empty boat that rowed itself over dry sand, and appeared round it in one frame. A player he caught, standing and well, was drawn as a body dragged on its back. A teammate was dragged by nobody visible, a drum rolled with no weight, and getting up, dying and leaving took one frame each.

## What Changes

- **One component for everybody.** `PersonLife` gives any composed figure a breath and a blink of its own, legs at the pace it goes, a look at who comes near, hands that move while it talks, and a gesture. Companions, neighbours, balseros, soldiers and the guests of a wedding use the same one.
- **Companions**: walk, run and swim with their legs and arms; stand apart from each other; step up to a build their skill helps and work at it; show thirst, hunger and fear on their body; throw their stone and their rope before your eyes; fall when they die.
- **Aboard**: companions sit, look out to sea, turn to a swell that comes and slide when it lands, reach out to a rider in the water, and swim from their seat when the deck breaks.
- **Soldiers**: a hop and a mark when they see you, the legs of a run and dust in a chase, a body bent over the place they search, always turned the way their cone looks. The squad rows its boat in, hauls it over the sand and steps away from it.
- **Captives** walk on their feet with their hands tied, on a rope to the soldier's hand, and sit in the boat.
- **What is dragged has weight**: a rope from hand to body, tugs, a furrow and dust, for a teammate and for a heavy find; two carriers lift it; let go, it drops.
- **Getting up** goes by sitting and kneeling, and whoever helped reaches out.
- **Quick chat moves the body**: a hop, both arms up, a hand to the mouth, a no, a start.
- **Crowds**: the couple at the wedding dances, the guests clap, the queue shuffles and looks ahead, and they walk off when it is over.
- **The dominoes have a table**, with seats round it and tiles that are slapped down.
- **The smugglers** come up the beach in their boat and leave in it.
- New picture: the dominoes' table (`tools/art/people_things.py`).

## Impact

- Specs: art-pass (seven requirements modified, fifteen added), npcs-dialogue ("Companions drawn aboard" and "What a companion brings" modified).
- Code: new `PersonLife`, `PersonTuning` (`person_tuning.tres`), `PersonVoice`, `CompanionLook`, `CompanionSpread`, `HelpingHand`, `ThrowLook`, `AboardLife`, `SoldierLife`, `DinghyCrew`, `CaptiveLook`, `PlayerActs`, `ChatGesture`, `DragLook`, `DragTrail`, `HeavyLook`, `RopeLine`, `CrowdManners`, `RadioNotes`, `GroundLook`, `DominoTable`, `LanchaTrip`; `PlayerLook`, `NpcBody`, `BalseroMate`, `CompanionBody`, `SetPiecePeople`, `SquadLook`, `DinghyLook` and `CrossingCompanionsLook` use them.
- Drawing only, but for one thing: the host lays what a companion brings 12 px before the player, towards the companion, and not under them. No body moves, no rule, time, cost or roll changes, and nothing new is sent. No sound is played; the moments that want one are signals.
