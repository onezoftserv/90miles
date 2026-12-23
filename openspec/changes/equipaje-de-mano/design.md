# Design: Equipaje de mano

## Context

Read against main at `7106203d` on 2026-12-23; the facts with files and lines are in `/mnt/project-files/v2-specs/medidas/facts/hands.md`, and the try of the rule in `v2-specs/medidas/tries/equipaje.md`.

- **A bag** has `slot_count` slots of `resources/crafting_tuning.tres` (12), and up to four more that worn gear adds (`Inventory._extra_slots`, today only the military belt's two). `Inventory._refit` grows and shrinks it. (The slot of Experiencia that `docs/GAME_DESIGN.md` and `inventory-hud` still speak of is not in the game; a box goes to the list.)
- **The strip already draws any count** up to fourteen, centred; the keys 7 to 12 do nothing with no slot behind them.
- **No recipe and no stage of the raft** asks for more than four kinds at once, the tool among them. A task reads every recipe again, those of v2 too.
- **The bundle** (`jaba_amarrada`: one rag, one rope) holds four stacks in one slot and opens anywhere. The bot tied one in 9 runs of 20 when it was made to. Hardly anybody needs one today.
- **Weight is no limit here.** Halving it was tried: no difference.
- **A garment on the body is not drawn.** Whatever the medida does with clothes lives in the strip and in the words.

## Goals / Non-Goals

**Goals:** a choice on the first beach (gloves for one more slot for good, or a bundle for four stacks in one); a use for what is there and nobody wears; a limit one can laugh at.

**Non-Goals:** a lower weight; a rule for the raft's locker, which is no luggage; drawing the outfit (a hat on the head would be the first thing, for the thread of the drawings); a new recipe; fewer slots for companions.

## Decisions

- **D1. Six.** Eight hardly bites (seven landed of ten, against eight) and is no joke. Six is what one can name without looking: water, food, rope, wood, a rag and one tool.
- **D2. Worn is not luggage, and has a pocket.** "What you wear does not count" by itself left six free slots whatever one wore, so nobody would have noticed it. With one more each, the trip starts tight and one dresses one's way out: gloves on the first island (in every one of the bot's twenty runs), Ramón's hat, the tire's sandals, a vest on half the islands with a wreck. Each has the cost it always had: fins walk slowly, neoprene is hot, sunglasses shine for the barracudas, the first squall takes the hat. Those costs mattered to nobody until now.
- **D3. The belt keeps its two** and gets its slot back, so an Ex-militar starts with seven free slots, and the others with six less what their oficio and their keepsakes bring.
- **D4. Eight more at most, fourteen in all.** That is what the strip draws today, on a phone too, where fewer slots are only wider ones.
- **D5. The bundle is taught, not given.** One row, once a run, at the only moment anybody wants it. The two things it is made of are on every first beach. **And the locker is told** the first time something does not fit with a raft built and none on it: six slots with no limit of weight, for three sticks and a rope, are the bigger half of the answer. A veteran makes one before the first crossing; whoever plays a Saturday for the first time would never hear that it exists.
- **D6. The garments speak**, once each, because nothing on the screen shows the outfit. Eight lines (the two hats share one), one for a garment with none of its own, and one for whoever has four on.
- **D7. In code.** `Inventory._extra_slots` adds for each worn stack its own slot and, if it adds none itself, one more, when `Medidas.on(&"worn_pocket")`; the cap (4) is `mini(8, 14 - base_slots())` then, in the four places that read it, so a base that grows one day never passes what the strip draws. The base is `fit_base()` of `las-medidas`. A garment's word on its card comes from the tuning's words for modifiers, as the belt's would.
- **D8. Two faults of today, mended for all.** `Equipo.blow_off` walks the slots while the bag shrinks under it, which reads past the end and tells nobody that the hat has gone. Walking them backwards would still read past the end with the hat in the last slot, for the bag loses two in the loop: it starts again from the first slot after each thing it takes, until a pass finds none. `RunSaveKeeper._fill_bag` means to put what is worn in first and does it in one pass, in a bag that grows only after the loop, so two of eight came back on the sand: the worn stacks go in one at a time, each in the first empty slot, and the bag grows after each; then every stack, worn or not, is set at the place it had, and only what finds no slot in the grown bag goes to the sand.
- **D9. The bot** puts on whatever it finds, ties a bundle when its bag is full, and leaves behind what it values least. It does not hoard, which is what the medida is about, so its numbers are of the cost and not of the fun. `--medidas=equipaje`.

### Numbers

One player, seeds 1 to 20 (1 to 10 for eight slots), the careful bot unless said:

| Bag | Landed | The same numbers today |
| --- | --- | --- |
| 8 slots | 7 of 10 | 8 of 10 |
| 6 slots | 13 of 20 | 16 of 20 |
| 6 slots, and what is worn gives a pocket | 10 of 20 | 16 of 20 |
| 6 slots, the middling bot | 7 of 20 | 7 of 20 |
| The same with the pocket, the middling bot | EQMID of 20 | 7 of 20 |

The pocket cannot make it harder than six alone, and as many coconuts were drunk (17.2 a run against 17.1); what differs is a capture, two sharks and the time spent dressing, which in twenty runs may be chance. It is harder for a careful player and not hopeless, so grade 2. For the Duet chat (the merge does not wait): six slots, one pocket each, eight more at most.

## References

- **Shattered Pixel Dungeon** (`Belongings.Backpack.capacity`, `Bag.java`, `VelvetPouch.java` and the other bags): a small pack, and bags that take one slot and hold a kind of thing each. The closest. Borrowed: a container that pays for its slot. We had it already in the bundle.
- **Brogue CE** (`MAX_PACK_ITEMS`, `numberOfItemsInPack` in `Items.c`): twenty-six letters, with what is worn among them. Rejected: that wearing costs room.
- **DCSS** (the player's `inv` in `player.h`): worn gear stays in the pack and keeps its letter there. Rejected for the same reason.
- **Don't Starve Together** (wiki [Inventory](https://dontstarve.wiki.gg/wiki/Inventory), [Backpack](https://dontstarve.wiki.gg/wiki/Backpack/DST)): worn things have their own places outside the fifteen, and one of them can be a bag that adds eight and takes the place of the armor. Borrowed: that room is something one wears, and that it costs what else could go there.

## Risks / Trade-offs

- **More to tidy.** The first beach with six slots is slower for whoever picks up everything. That is the medida, and it is chosen.
- **It goes well with La venganza del cangrejo** (food that is left at a nest is food not carried) and badly with Operativo nacional for whoever counts on carrying water through the day: the pair is measured in the build.
- **Taking fins off to put sandals on** with a full bag swaps one pocket for another; not tried. A test does it.
