# Design: Balsa de segunda mano

## Context

Read against main at `7106203d` on 2026-12-23; the facts with files and lines are in `/mnt/project-files/v2-specs/medidas/facts/hands.md`, section 3, and the try of the rule in `v2-specs/medidas/tries/balsa.md`.

- **A leak** drains 0.5 a second until a hold of 2 s plugs it, three at most; only debris opens one (`scripts/crossing/crossing_leaks.gd`, `scenes/crossing/crossing.gd`). Papo closes one in 4 s, the next plug within 10 s takes half, the hand pump halves the drain, floating the raft again clears all.
- **Ashore a raft has no leak.** It is a state of the crossing, and `CrossingLeaks` holds only the open ones: a plugged leak is nothing at all.
- **Five places take integrity at once** from the shared deck: `Crossing.hit_vessel` (rocks, waterspouts, sharks, the sperm whale's dive), `hit_every_vessel` (squall), `hole_vessel` (debris), `CrossingSwell.land` and `CrossingSail.on_squall`, the last one in the same instant as the squall that tore the sail.
- **"It leaves with a hole", literally,** is 1.3 points and two seconds once a crossing. Nobody would know the medida was on.
- **By the clock** it is hard and dull: opening 10 s after each plug, 4 runs of 10 landed against 9; every 20 s, 7 against 8.
- **Alone the same hands** paddle, plug and pull ropes. With four, riders are free 77 to 79 seconds of every hundred.

## Goals / Non-Goals

**Goals:** a raft one gets to know; the sea's blows worth dodging twice; a job for the third and the fourth friend; a use for a rag on every beach.

**Non-Goals:** more leaks everywhere; a raft that weighs, turns or costs more; a hole in boats; a hole that grows.

## Decisions

- **D1. By blows and not by the clock.** What reopens it is what the player can see coming, dodge or hold against. It turns a tax into a reason.
- **D2. One, always the same, in the same place,** in the stern corner by the left paddle: 1.6 tiles west of the deck's middle and 0.7 south, as it was tried. One learns where to stand. It is besides the three ordinary leaks, or two pieces of debris would close the matter by filling the count.
- **D3. Twice as fast as another.** At the ordinary pace, going to it could wait, and mostly did.
- **D4. The rag takes one blow with it.** First it only kept the hole shut until the first blow, and so was worth two seconds. Taking a blow for you, it is worth a run across the deck in the middle of the sea, for a thing that also makes gloves, a bundle and a bandage.
- **D5. Anybody can put it in,** and the mechanic's caulking counts: their one craft with a rag has to know about holes.
- **D6. What counts as a blow:** one call, `Crossing.blow(vessel)`, in `hit_vessel`, `hit_every_vessel`, `hole_vessel` and `CrossingSwell.land`, and not in the sail's own tear: with one there too, a squall over a set sail would take the rag and open the hole in the same instant. A swell that found somebody holding on takes nothing and makes no call. A raft that broke of that blow opens nothing.
- **D7. A fish now and then.** One of the five questions a medida has to answer (`las-medidas` D1) is whether it gives something back. One in four, at the first plug of a crossing, by dice of its own: about one a run. It is a raw fish: lunch for whoever has a fire. For a rider's own hold and not for Papo's, or the best plug aboard would eat it.
- **D8. Every raft has it,** the second one a run builds too. A raft is always somebody else's.
- **D9. Below an ordinary leak, beside the paddle.** An ordinary leak goes before the paddle (`crossing`, "Which job a press takes"). This one is there on every crossing, less than a step from the left paddle, and would take the press of whoever steers past a rock. So one goes to it: `priority` 0 on its point and not `plug_priority`.
- **D10. In code, at sea.** `CrossingLeaks.open_at(vessel, spot)` gives a leak a place, and the count of three passes over it. `Crossing.hueco` = {`state`: OPEN, PLUGGED or RAG; `leak`: the id of the open one or -1; `opened`: how many times; `first_plug`; `last`: who plugged it} is host state, in the play state and in `CrossingSnapshot`: without it no client and nobody who comes in halfway could draw a hole that is shut. The leak itself is an ordinary row, and its pace is read from `hueco.leak`; its drawing is its own, with none of a leak's spurt, growth or drop (D14). Two places tell a blow from a drain by how fast the raft lost integrity (`scripts/audio/sea_sounds.gd`, `scenes/crossing/crossing_hits.gd`), and companions talk at sea only with no leak open (`scripts/npc/sea_talk_keeper.gd`): the first two take this pace as a drain, the third passes over the hole.
- **D11. In code, ashore and back.** The rag goes `Raft.rag` → `IslandRoutes.departure_rag` → `Crossing.hueco` → `CrossingResult.rag` → the beached raft, and through `IslandTravel._tow_raft` when it goes behind a boat; `RunSaveKeeper` keeps it as it keeps `raft_tied`. It is not an eleventh fitting: fittings are counted, listed and torn off. Its job is an output of its own, `RecipeData.OutputKind.VESSEL_RAG`, appended last: a repair is refused at full integrity, which is just the new raft that needs its rag, and a tie is offered only while a hurricane's are open. `Raft.is_job_recipe`, `offers` (the rule on and no rag in), `refusal`, `finish_job` and `Crafter` have its case; the caulking sets `rag` in its own `finish_job`.
- **D12. Not always the same hands.** With four aboard one hole is nothing: the first rider starts within reach of it and plugs without a step, and the other three never touch the medida. So the hole gets tired of whoever plugged it last. Alone it never does.
- **D13. The bot** puts a rag in when it has one to spare, plugs the hole before it paddles, and stands within three steps of it. `--medidas=balsa`.
- **D14. How it looks, and what must not cover it.** `docs/v2/art/balsa-de-segunda-mano.md` has the sheet, its cells, its layers and a try of it in the running game. Two things of the rules follow from the drawing. No ordinary leak opens at (-1.5, 0.5), one of `CrossingLeaks.DECK_SPOTS`: its jet would be lost in the big one, 3 px away, and nobody could tell the two presses apart; three spots are left to the west for three leaks. And on the two beaches where the raft's locker would stand on the hole, it goes to the other side of the stove.
- **D15. Its words go under the raft.** Today a prompt at sea hangs under the rider it would cover, 18 px below the deck's middle: right over the hole, at the very second one has to see whether the plug held. With the hole aboard every prompt that goes under a rider starts 32 px below the deck's middle, clear of the hole and of the plug on its cord. Ashore the rag's job has its words under the raft too, 48 px below the middle of its picture, or under the feet of whoever stands there. The cutter's beam of `ya-tienes-expediente` puts eyes over the riders and the prompt over the highest of them; with both on, this one keeps its place. The hole's own prompt stays 32 px under the deck's middle, under the beam too, for it covers no eye; every other prompt goes over the highest eye.

### Numbers

For the Duet chat (the merge does not wait): 1.0 a second, one rag for one blow, one fish in four, 4 s for whoever plugged it last.

Tried in a copy of the game with the run bot, alone. Its rag was a harsher one than D4's: the first blow took it and opened the hole. "Raft" is what the raft had left on landing on islands 2 to 6.

| | Careful, 20 numbers | Middling (0.72 at sea), 20 numbers | Raft, careful |
| --- | --- | --- | --- |
| Without | 16 landed | 7 | 61, 63, 49, 49, 41 |
| The hole at 1.0, that rag | 13 | 5 | 58, 52, 44, 29, 28 |

And only at sea, 120 crossings a row over the same seas, from a raft at 97:

| | Raft at the end, careful / middling | Broke |
| --- | --- | --- |
| Without the medida | 68 / 55 | 3 / 13 |
| 1.0 a second, no rag | 51 / 37 | 14 / 31 |
| 1.0, the rag goes and the hole opens | 58 / 43 | 12 / 29 |
| **1.0, the rag takes one blow (D4)** | **63 / 50** | **8 / 20** |
| 1.0, a rag that lasts the crossing | 68 / 55 | 3 / 13 |
| 1.5, the rag goes and the hole opens | 60 / 45 | 10 / 23 |

At 0.5 a second eight of ten landed, as without it: nobody would know it was on. A rag that lasts the crossing switches the medida off. The bot found 2.4 rags a run for six crossings, so they do not reach. Without a rag the hole opened 2.1 times a crossing, with one 0.9. It broke no careful raft on crossings 1 to 3; the last one is where it kills. If a person finds it cruel, the first thing to lower is the drain.

## References

- **Shattered Pixel Dungeon** (`CursedWand`, `Weapon.Enchantment` curses; `ScrollOfRemoveCurse`): a thing that comes to you with a fault one learns to live with or pays to be rid of. Borrowed: the fault has a character of its own. Rejected: being rid of it.
- **Brogue CE** (negative runics, `W_PLENTY`, `A_VULNERABILITY` in `Items.c`): a fault that acts when one is hit. Borrowed: that.
- **DCSS** (`unrandart`s with a price, `art-data.txt`): good things with one fixed drawback. Rejected: the good half; here it is the raft everybody has.
- **Don't Starve Together** (wiki [Leak](https://dontstarve.wiki.gg/wiki/Leak), [Boat Patch](https://dontstarve.wiki.gg/wiki/Boat_Patch)): a boat that opens where it hits something, and patches made beforehand on land. Borrowed: both, for one hole. Rejected: a leak for each hit.

## Risks / Trade-offs

- **Two seconds more at the worst moment.** After a blow a lone rider may already be plugging what the debris opened, or climbing back. The hole waits: at 1.0 a second it can be second.
- **Whoever finds a boat plays without it** for that crossing. It is a reason to look for one, and that is an answer too.
