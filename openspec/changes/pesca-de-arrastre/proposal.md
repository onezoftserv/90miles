# Proposal: pesca-de-arrastre

## Why

A crossing has plenty to dodge and nothing to gain but flotsam. The study's row ("Pesca de arrastre": a fish worth having, which bleeds and draws the shark; 1 or 2 per crossing) asks for a chosen risk at sea: food for the next island against a fin now. It also gives the fishing line, which so far only works at a tide pool, a second use, and feeds salpreso (a fish landed at sea can be salted ashore).

## What Changes

- **A stern line.** A raft or the car (any shared deck) has a hand line at its stern. A rider aboard who carries an item that line-fishes (the existing *Nylon y anzuelo*) holds interact there for 1 s ("[E] Echar el cordel por la popa") and the line trails for the rest of the crossing with nobody at it.
- **1 or 2 bites a crossing.** The host rolls them when the crossing starts (data). A bite on a line that is out is called ("¡Picó! ¡Al cordel, a popa!") and waits 6 s for a hand; a bite on a line that is aboard goes by unseen.
- **Reel and ease.** With a fish on, holding interact at the line reels and letting go eases. The fish rests (1.6 s) and runs (1.2 s) in turn; the float darts and the line draws red while it runs. Reeling while it rests brings it in; reeling while it runs brings nothing in and loads the line; easing unloads it while the fish takes a little back. A line loaded to the top parts: no fish, the line loses 3 uses and is aboard again. A fight of 25 s with no fish landed is lost.
- **A fish worth having.** A landed fish is 2 raw fish to the rider who landed it; the line loses 1 use and goes on trailing.
- **It bleeds.** The blood of a landed fish draws a shark: a shark pass 8 s later, with the usual fin, warning line and shoo. If the plan already held a pass further on, that one is called off and this one takes its place (so the shark comes sooner, never twice); at most one such shark a crossing, and none while a fin already circles.

## Solo

One rider does all of it: pay out, walk back to the paddle, come back at the call, reel and ease, then shoo the fin. No step needs a second hand. In a party one rider fishes while another paddles. Boards and swimmers have no stern and no line. Tests run with exactly 1 player offline (`test_pesca_de_arrastre.gd`) plus host and client (`test_crossing_sea_changes_net.gd`).

## Numbers (provisional, all data: `game/resources/troll_tuning.tres`)

| What | Value |
| --- | --- |
| Bites a crossing | 1 or 2, at least 20 s apart, none in the first or last 12 s |
| Pay out | 1 s hold |
| Bite waits | 6 s |
| Rest / run | 1.6 s / 1.2 s |
| Reel | 0.3 of the way per second (about 3.4 s of clean reeling) |
| Load while reeling a run | 0.9/s; eases 0.6/s; the fish takes back 0.08/s while it runs |
| Landed | 2 raw fish, 1 use of the line |
| Parted | 3 uses of the line |
| Blood | a shark pass 8 s later, at most 1 a crossing |

## Calls made without the owner (review after playing)

1. No new item: the existing fishing line is the line, and the catch is 2 of the existing raw fish.
2. The line needs no rod holder or fitting; every shared deck has a stern.
3. The blood shark replaces a later pass of the plan instead of adding to it.
4. A bite the party is not fishing for is silent (no "you missed a fish" line).
5. No sound; the line, float and bars are drawn shapes.
