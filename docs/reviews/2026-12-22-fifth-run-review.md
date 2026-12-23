# Fifth-run review, 2026-12-22

Played and measured as somebody on their fifth to tenth run, who knows the rules and wants to win. The questions: which choices are always the same, what is never worth it, where a run goes slack, what can be cheesed, and what stops surprising.

Method: the running game played by key (the first cay, the captures, boats, swims and the guard's landings); the run bot, careful and alone, on 40 seeds on one set of seas, once for each oficio and each raft fitting; 40 swims from each of islands 1, 4 and 5 with nobody at the keys; and the item, recipe and route tables read whole. A difference of four or five wins in 40 is chance.

## Findings, worst first

| # | What happens | Fix |
| --- | --- | --- |
| 1 | A lone Médico or Maestro wades in on purpose, is caught at 67 s, talks for a minute and stands on the second cay with everything. It works on every patrolled island: the fastest way off for two oficios of six, and it needs nothing | `un-favor`: the captain does it once a run |
| 2 | The first two cays take seven to nine minutes whatever you know. Everything for the raft can be in the bag after one minute and the raft standing after four or five (the work takes more energy than a full bar, and midday work costs a heatstroke), and the guard sees every launch until night. Lighting a fire to draw them, the first thing a player who knows them tries, landed three soldiers and changed nothing at sea | `candela-lejos`: while they look at a fire or a racket far from the raft, nobody watches the sea |
| 3 | Taking any boat threw away the raft, its locker, stove and fittings. So the boat found on islands 3 to 6 was the wrong choice for whoever had built well, and nobody said so | `a-remolque`: the eight boats with an engine or oars tow it |
| 4 | Alone, the Músico has nothing: their skill lifts others, and they build slower. 18 and 16 of 40 landed on two sets of seas, against 23 and 26 for the Pescador. Seventeen died of thirst on the first, thirteen of them after the raft was not ready by the first dusk | `candela-lejos` gives the maracas a use alone (they carry 12 tiles, and the patrol comes to look). The numbers are below |
| 5 | Islands 3 and 4 hold the most people and set pieces and are left in under two minutes: median stays of 108 and 106 s. The raft lands at 58, the wood to mend it washes up beside it, and nothing inland is needed | `la-que-no-salio` |
| 6 | No single raft fitting shows in the wins. Given free at the start, one at a time, 40 runs land 27 times (the drum), 25 (nails), 24 (packing), 23 (fenders), 23 (lamp), against 23 with none. All five together land 29 and, on a second set of seas, 34 against 26. Building one is a gesture; building them all is a plan | Numbers, below |
| 7 | Salt is one pick-up in ten (22 a run, three or four an island) and a run uses two or three | None needed: counted wrong, see below |

## Numbers, for whoever holds the difficulty

Nothing here was changed. Careful bot, alone, seeds 1 to 40, `--sea=1` unless it says otherwise.

- **Oficios:** Maestro 25, Pescador 23, Médico 22, Mecánico 20, Ex-militar 18, Músico 18. On a second set of seas (`--sea=2`): Mecánico 31, Pescador 26, Maestro 25, Médico 24, Músico 16. Only the Músico is last on both, and thirst is what ends them: 17 and 19 of 40.
- **`raft_relleno` and `raft_defensas`** cost the same inner tube and rope: +15 of raft, or every hit a quarter lighter. One mend, a wood and a rope, gives 35. Neither shows in the wins, so the packing could be worth more.
- **Nails:** 17 lie on the ground in a run. Four of them are the +20 of `raft_clavazon`, the cheapest strength there is, and the bot never fits it.
- **`candela-lejos` on and off:** the same 40 runs to the second. The bot never lights a fire to lure, so it says nothing about how much a person gains; by hand the raft can stand after four or five minutes and the bot leaves the first cay after nine and a half, so an estimate is three minutes or more saved there. The whole way was not played in one go.

## Looked for and not there

- **Quitting to undo a loss.** The kept run takes the worse of the two states, and a capture and a hurt are written as they happen.
- **A trader loop.** Traders' shelves are counted.
- **The swim with the binoculars as the only answer.** The first cay always has it, and it is close to free: 60 s, nobody at the keys, 40 of 40 across, a median of 100 of health left. It costs the raft, which has to be built whole on the second cay, and all the energy. Leaving islands 4 and 5 (it is dealt there on some reefs and rocky cays) the same idle swimmer still never died in 80 tries, but lands with a median of about 80 of health, 30 at worst, and from island 5 with no energy at all. That is a real choice, and with the decoy the raft has an answer to it. A whole run made of swims was not tried: the last bar does not offer one, so it would end by building a raft there.
- **An oficio that wins by itself.** The best on one set of seas (Maestro) is third on the other. One does lose by itself: the Músico, finding 4.
- **A fork that is always right.** Runs through each island 3, 4 and 5 won between 40 and 80%, and the seeds behind the two ends are three or four.

## How a run is lost (2026-12-23)

58 lost runs of the careful bot, alone, over three sets of seas: thirst 32, drowning 11 (ten of them on the last crossing, the raft gone on the way), the hammerhead 4, El Viejo 3, hunger 3, the American cutter 2, a shark 1, and 2 the bot got stuck in. The two commonest were played by hand to the end card, asking whether somebody could tell it was coming and what to do.

- **Thirst.** The words are there (a line at 50, at 25 and when it starts to kill; a heart that beats; a tip on the end card that says what to do next time). The picture was not: 50 seconds from full health to dead, on a sunny beach like any other. `en-un-hilo` keeps the edges red.
- **Drowning.** The raft breaking says what to do about it. After that, energy runs out in about 45 s and health in 20 more, and the character spent them saying they would sit down and wanted an aloe. `en-un-hilo` gives the swimmer their own words.
- **A dead end on the last bar.** A raft that landed there at 10 of 100 could not be launched (30 is the line) nor mended (a mend takes a rope, and the bar has none), while the goal row said to mend it. A raft worn to nothing was better off. `la-soga-que-quedaba` leaves one rope beside it.
- Not changed, for whoever holds the difficulty: from a lost raft at mile 78 a rested swimmer with nothing in the bag dies at mile 88.

## Ánimo (2026-12-23)

Nobody had looked at it. Over 20 lone careful runs it mostly fell: some 25 a night, and the player spent a fifth of the readings under 20 (a grey world, visions, energy draining) and another fifth under 50. The screen tells it well. The advice was false: the player asks for a fire, and a fire gave 5 once. `al-lao-de-la-candela` makes sitting by one worth 4 a minute.

## A mild trick left in

Being caught on purpose on the first cay costs the fire sources and sends the patrol to port for five minutes, so a player with the raft's materials in hand can build and leave by day. The second capture on one visit costs the same. It is slower than the decoy and takes the lighter, so it is no longer the best answer to anything.

## Proposals

**A. A reason to go inland on islands 3 and 4.** Not more clock and not less wood. The reef's flotsam line gives the wood for one mend at the raft; what makes the raft *better* (nails, the tube, the drum) could lie at the named places and no longer on the beach. A player who only wants to leave still leaves; one who wants a raft that reaches Florida walks. It moves finds and adds none, so it needs one measured pass by whoever holds the difficulty. *Done another way, as `la-que-no-salio` (2026-12-23):* measured on the ground, most finds already lie far inland (the reef's ropes at a median of 81 tiles), so moving more there changes little. What was missing was something to want and a way to know it is there: each of the two islands now holds one thing somebody left, one pick of three, and a red rag that shows the way.

**B. Salt in handfuls.** *Withdrawn (2026-12-23).* The count behind finding 7 was of handfuls and not of pick-ups. An island lays two crusts of two handfuls each (`FoodTuning.salt_spots`, `salt_units`), which is what this asked for.

**C. Something new after run twenty.** What a run holds is seen by the sixth (play-again review). `docs/v2/new-content.md` is the answer and nothing here adds to it.
