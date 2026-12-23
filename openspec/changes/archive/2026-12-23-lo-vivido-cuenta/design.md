## Context

The profile keeps lifetime counts by name (`Perfil.add_count`, section `cuentas`): crossings by route, times stood up, captures, island families, landings by oficio and by companion. `RecuerdosKeeper` counts for its own player through the run and adds it all at the end.

## Decisions

- **D1. Read at the end, from what the party shares.** The keeper's own counts live in memory, so a client whose game crashes and comes back loses the first half. The run's flags and the party's kills are the host's, reach whoever joins, and are kept with a run left for later. So the new counts are one pure reading of the run's end (`LifetimeCounts.of_run`), and what was not in the flags yet is put there by the host.
- **D2. By name, not in totals.** `favour_ramon_la_nasa`, `scene_la_cola_colarse`: v2 can add them up, and cannot take a total apart. It is what the profile already does with routes and companions.
- **D3. Caught means taken, freed later or not, and it is the party's.** "Without ever being caught" is the hard reading on purpose: a softer one can be made from the old count of captures, a harder one could not.
- **D4. A boss driven off counts only if the party did not kill it later in the run.** The logro is for sparing it.
- **D5. The names never change.** They are written in every player's file. A test holds each to the 48 characters the profile takes, because it drops a longer one without a word.
- **D6. The marks are named in `RunRecord`**, which names no scene, so the session and the capture scene can use them without closing a loop of scripts that load each other.
- **D7. Scenes about a death are counted like the others** (el ahogado). A count is not a prize: the plan already says no logro is given for a death.
- **D8. Clean means no animal died of the party, whatever the album says.** The album counts blows only. A hutía or an iguana caught by hand, a trap's catch and a nest kicked in give the same meat with no kill counted, so a party that lived on hutía would have landed clean. One mark covers them all. A fish on a line does not count: it is an item from the water, never an animal met; the hooks and nets are not what "No maté ni una mosca" is about.
- **D9. Both marks stay done.** A run kept for later begins its island again with the flags it brought to it, and `RunSaveTuning.kept_flags` names the harm that stays. Being caught and hunting are on that list; without it, leaving and coming back would have washed them off.

## References

- **Brogue CE** (`rogue.featRecord`, `featTable`, `Rogue.h` and `RogueMain.c`): feats that begin true and are lost by one act, like never using magic, are judged at the end of the run. Borrowed: "landed free" and "landed clean" are judged at the end, from marks. Left out: it judges only the run at hand, so a new feat knows nothing of the past, which is what this change avoids.
- **Shattered Pixel Dungeon** (`Statistics.qualifiedForNoKilling`, `Statistics.storeInBundle`, `Badges.validateNoKilling`): the mark "nothing killed yet" is lost by one kill, and the marks travel in the run's own save, so leaving and coming back does not lose them. Borrowed (D1, D9).
- **DCSS** keeps its history as lines of what happened, not as totals (`hiscores.cc`). Same idea as D2.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`): our notes have nothing on counts kept between worlds. Nothing borrowed.
