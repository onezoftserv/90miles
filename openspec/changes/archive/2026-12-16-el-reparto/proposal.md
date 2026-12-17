# Proposal: el-reparto

## Why

Each fork stop holds chains of its own. The mangrove is offered only at island 3 (`journey` "The island 3 fork": "The mangrove is offered on island 3 only"), and the rocky key only at island 4 ("The rocky key at island 4": "no other stop holds `rock_colony`"). So island 3 is the same fork on every run, the reef or the mangrove, and the rocky key is always the fourth island. The `TASKS.md` follow-ups of both chains wait on one thing: "a mangrove on island 4 once a pool can skip a visited chain" and "a rocky key on island 3 once a pool can skip a visited chain". Today two pools cannot share a chain, because a run could then meet the same chain twice in a row.

## What Changes

- **A shared chain is offered at one stop a run.** When two stops' pools both hold a chain, a run is offered it at one of them at most. The main line, the reef, is the exception: it can be offered at every stop. The run seed deals the stops in order, and each stop's deal leaves out any chain an earlier stop's deal offered. So a run never meets a shared chain twice. A chain offered at island 3 and not taken is not offered again at island 4.
- **The deal stays a function of the seed and the index.** `Journey.offers` still depends on nothing else. Every peer, a joiner, the libreta's route, the lighthouse's view ahead and the run bot deal the same, with nothing sent. A choice at one fork still changes nothing a later fork offers. Run seed 0 deals as before.
- **The shipped forks.**
  - Island 3 holds the reef (weight 1), the mangrove (1) and the rocky key (0.25), and offers two.
  - Island 4 holds the reef (1), the lighthouse (1), the rocky key (1) and the mangrove (1), and offers two, leaving out whatever island 3's deal offered.
  - Most runs still meet the mangrove at island 3 and the rocky key at island 4. About one run in ten is offered the mangrove at island 4, and about three in ten the rocky key at island 3. The lighthouse is offered a little more often than before. The design records the measured shares.
  - Seed 0 still deals the reef and the mangrove at island 3, and the reef and the lighthouse at island 4.
- **Ramón stands on island 3 whatever it is.** He already stands there when island 3 is the first reef or the mangrove key. He now also stands there when it is the rocky key: beside the flotsam line, with *Las nasas* laid in the shallows beside deep water, as at the reef's edge. He stands on no other rocky key island number. A mangrove at island 4 has no Ramón, because he was on island 3.
- **Nothing else moves.**
  - Islands 3 and 4 keep their miles, stages, acts and ramp, whichever chain they hold.
  - A chain at its guest stop is generated from the run seed and that index, as every chain is.
  - Every run is still 6 islands.
- **Tests and the run bot.**
  - Tests pinned to a seed whose deal moved get a new seed.
  - The run bot's headings work unchanged: `--heading=<chain>` takes that chain at whichever stop offers it.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `journey`:
  - the journey's data: a chain two stops hold is offered at one of them a run;
  - the shipped forks;
  - the island 3 fork;
  - the rocky key at island 4.
- `npcs-dialogue`: Ramón on the rocky key when it is island 3.

## Impact

- **Data:** `journey.tres` (stops 3 and 4) and `npcs/ramon.tres` (one spawn rule).
- **Code:** `Journey.offers` leaves out the chains earlier stops offered.
- **Tests:**
  - the deal's rule, and the shipped forks over 2,000 seeds;
  - both guest chains generated at their guest index;
  - Ramón's rule on the rocky key;
  - a solo run that sails to the rocky key at island 3 and meets Ramón, and one that sails to the mangrove at island 4;
  - seeds re-picked where a pinned deal moved.
- **Bands:** the shipped journey measured before and after, with the party taking the first offer and a random one.
- **Docs:** `docs/ISLANDS.md` (the journey's forks) and `TASKS.md` (both follow-ups).
