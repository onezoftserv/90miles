# Proposal: la-fauna-del-cruce (the sea creatures of the crossing)

## Why

The crossing creature roll (`CrossingCreatures`) has been built since the perch ride, but no shipped creature has a crossing spawn rule, so the open sea between islands holds nothing alive except the shark passes and the encounters. `docs/BESTIARY.md` lists five sea creatures that belong to the crossing itself: the remora (#20), a jellyfish bloom (#21), the needlefish (#22), the hammerhead (#24) and the sperm whale (#25). Each asks the riders a different small question: guard your fish, steer, put the fire out at night, stay out of the water, hold on.

## What changes

- Five new creature files with crossing spawn rules (`remora`, `medusas`, `agujon`, `cornuda`, `cachalote`), five new brains (`CLING_THIEF`, `DRIFT_FIELD`, `LIGHT_LEAP`, `ESCORT_STRIKE`, `SURFACE_DIVE`, appended to `CreatureData.Behavior`), hand-made art drawn by script, a journal note each and a sight line each.
- The crossing creature roll is told the real distance band of the crossing (`CrossingCreatures.band_for_island`): islands 1–2 COAST, 3–4 MID, 5 FAR, the last FINAL. Until now the shell always passed COAST. The crossing plan itself still gets COAST, so its balance does not move.
- None of the five rides off the sandbar or the coast cay: the remora, the bloom and the needlefish come from the third island's crossing on, the hammerhead and the whale from the fifth.

## Out of scope

- Paralysis from the bloom and Navigation seeing it early; the needlefish's torch decoy; the remora's `night_thief` variant at the fishing lines (BESTIARY notes each as not built yet).
- Balance numbers beyond the BESTIARY's first draft (the difficulty tuning owns them).
- The sea snake (#23), which lives on far reefs, not the crossing.
