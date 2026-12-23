## Context

What is there (read at `5b747789` to `0582f1f8`; measures and reading in the project files, `v2-specs/facts/k3` and `k4`; 68 lone runs of the careful bot and 160 logs):

- Food hardly spoils in a run: 0.44 units rot, nearly all raw fish. Hunger ends 1 lone run in 160, thirst 21. The tourists' cooler keeps food at half pace, and the raft's locker slows nothing on purpose (`el-cajon` D3).
- Nothing at sea reads weight. The toilet already uses "it is heavy" for a softer squall. Every landing loosens the raft by 30 to 45.
- Four gulls nest on island 1. They take 2.3 coconuts from a lone player there, four in more than half of the runs, and in the rest of a run all other thieves together take about one. On the last crossing the galleguito takes 0.6 of something.
- A squall hits at sea about once in a run before the Strait, and always on the Strait, at 66 seconds. The galleguito's first bite is at 64, the second at 124.
- `EndingArtData` lists a picture's props, each with one flag. Four pictures by eight things would be 32 of them.

## Goals / Non-Goals

**Goals:** the eight businesses; a thing that is useful on land and one that costs on land, now that there are people to sell them to; the thing in the picture.

**Non-Goals:** a fridge that keeps food; a box with slots; a cake that draws crabs, the patrol or the rémora; a line about the cake you promised at home; the thing in *Devuelto* or with the family (neither lands with it).

## Decisions

- **D1. The fridge keeps nothing.** The plan said "keeps food". It would save a fish or two in a run, which nobody would notice; the cooler already does it, closed, at half pace, because a box with no ice cannot stop time; and a fridge with no power that did better would be the one lie among eight things that say the truth. As a box of its own it would drop what is inside when it is sold, lost or dragged off. So it does what an open box does in a downpour.
- **D2. Two cups for each rider, at the hit.** Water is what a run lacks, and a squall at sea has no good side today. With the fridge there is a question before leaving under a dark sky: now, wet, with the cutter in port and water aboard, or later. At the hit and not little by little, because the rain that follows lasts 12 to 25 seconds, less than one cup of the rain catcher. Into the bag, and what does not fit is drunk on the spot. Loose, it goes over in that same squall before it gives anything (the first part's D9). Ashore it catches nothing: it rains in more than two stays of a run, and that would be seven cups for nothing.
- **D3. It is paid for on the beach.** Ten more of integrity at each landing, on top of the 30 to 45: about one and a half more mends in a run, never the end of a sound raft, the same for one and for four. It bites on islands 5 and 6, where rope is short, so it is a thing to enjoy early and sell in time, which `quien-da-mas` makes possible. The toilet's weight steadies the raft and the fridge's does not: each says what its own does, and nobody has both.
- **D4. Two people feel it too.** Two carry anything at walking speed today, by one number for the whole table. A row may now have its own: the fridge 0.6. Alone, 0.25: from Felo to the raft 14 to 28 seconds.
- **D5. The cake is for the gulls.** A gull that has it within 12 tiles of its nest goes for it before any food, on the ground or in a hand, bites plaster, takes nothing and flies off for its 30 seconds. On the crescent Felo stands in sight of both nests, so it works before anybody touches it; 12 tiles and not the usual 8 so that the raft is in sight of the nearer one too. It has to win over food that is closer, or it protects nobody. Whoever drags it across an island has the gulls overhead and their coconuts safe.
- **D6. At sea, the galleguito's bite.** With the cake aboard its roll is spent on it. It still sits on a head: its line, its ten of Ánimo and its mark in the endings hang from that. The three gulls that are only drawn, by day, sit on the cake; nothing depends on it.
- **D7. Three tiers, one a squall.** If one squall ruined it, as it ruins the mattress, on the Strait it would be a lump two seconds after the galleguito's first try, and a lump in every picture. With three it arrives with one or two: "salió de tres pisos y llegó de uno". With none left it fools no gull. Rain ashore does nothing to it, as with the mattress.
- **D8. Four of eight answer the squall,** each its own way: a softer hit, a wet mattress, water, a tier less. It is the one danger every run has, it is announced, and one may wait it out; so what it does to the thing you carry is the right place for the thing to matter. None of the eight is about the weather alone.
- **D9. The picture has a place for a thing, and not a list of things.** `EndingArtData.thing_at`, "none" by default so the places' pictures of `donde-caimos` stay whole; the picture asks the run's flags for a `tareco:<id>` and the thing's row for its drawing. Measured with nine people, every hull, ten chairs and a thing as big as the fridge: *Todos* (106, 84), *Los que llegamos* (148, 78), *Solo* (266, 66), *El Niño* (236, 86).
- **D10. In the ending's own picture, never in the place's.** The places draw nothing that was on the raft and their pages name nobody aboard. On the beach it stands where it was unloaded; at the pier and at the pay phone somebody has already dragged it there, which is the joke. So that the line is read over the thing, Felo's line comes right after the raft's page in *Todos* and *El Niño*, whose own picture is the first, and stays in the credits in the other two, whose own picture is the last.
- **D11. A cake in the album.** The album of the Recuerdos builds its pictures from the endings kept and knows no flag, so it shows no thing. Left so: that page is about who.
- **D12. Numbers** for the Duet chat (rule 9 of `docs/v2/new-content.md`; the merge does not wait): two cups, ten a landing, the drag (0.25 and 0.6; the cake 0.4), 12 tiles, one tier a squall.

## References

- **Don't Starve Together** (wiki: [Ice Box](https://dontstarve.wiki.gg/wiki/Ice_Box), [Heavy Item](https://dontstarve.wiki.gg/wiki/Heavy_Item)): a box that slows spoiling with nothing to feed it. Rejected for the third time (`el-cajon`, `la-nevera`): here salt and fire keep food. The joke is that this one has the shape and nothing else.
- **Brogue CE** (the monkeys: `MA_HIT_STEAL_FLEE` in `Globals.c` and `Monsters.c`): a thief that takes one thing and runs is a nuisance with a face, and the answer is to give it nothing worth taking. Borrowed: the thief stays and only what it goes for changes. Rejected: chasing it to get the thing back.
- **DCSS** (`mon-act.cc`, `_monster_eat_item`; `mon-util.h`, `mons_eats_items`: the jellies): what lies on the ground can be more interesting to a creature than you are. Borrowed whole, for plaster.
- **Shattered Pixel Dungeon** (`SurfaceScene.java`, which draws the ally you came out with, or a rat): who came out with you is in the last picture. Borrowed: one drawing in the picture that is there, and no new picture.

## Risks / Trade-offs

- **The cake may be too good for a beginner.** It is the one thing that makes island 1 easier without leaving it. Felo does not come on a player's first trip, and it is one run in sixteen.
- **It may pull gulls off nests nobody has found.** Twelve tiles of sight on the lighthouse and on the colonies of the rocky cay has not been played. The tests on those islands say how far; if it does, the longer sight is for island 1 alone.
- **A fridge late in the run is a bad idea,** and the game says so only by its landings. The notice at each one is there for that, and Felo's third line.
- **A reef may show two fridges:** there is one among the wrecks since v1. They are told apart by size and by the door, and nothing is said of it.
