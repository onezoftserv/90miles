# Tasks: la-gente-tambien

- [x] 1. `PersonLife`, `PersonTuning` and `PersonVoice`: a body that breathes, blinks, looks round, turns to who comes near and moves its hands as it talks
- [x] 2. Companions: legs, facing, places of their own (`CompanionSpread`), what they need and fear on their bodies, a limp while a status slows them, their death in steps (`CompanionLook`)
- [x] 3. The stone and the rope leave the hand (`ThrowLook`); a roped player is drawn being brought in
- [x] 4. A companion works at a build its skill helps (`HelpingHand`)
- [x] 5. Aboard: they sit, lean, turn to the swell, hold on, reach out, cheer, fall in and swim (`AboardLife`)
- [x] 6. Neighbours live (`npc.gd`); the talk window says whose words are coming out
- [x] 7. The other balseros carry in their hands and set down (`balsero_mate.gd`)
- [x] 8. The wedding dances and claps, the radio sends out notes, the queue shuffles; sent away, they walk off (`CrowdManners`, `RadioNotes`, `set_piece_people.gd`)
- [x] 9. Soldiers: the start and the mark, the run, the search, the grab, the cone they really see with (`SoldierLife`, `squad_look.gd`)
- [x] 10. The squad rows, hauls and steps out of its boat (`DinghyCrew`, `dinghy_look.gd`)
- [x] 11. Captives on their feet on a rope, then sitting in the boat (`CaptiveLook`, `PlayerPose.pick`)
- [x] 12. A dragged teammate on a rope, in tugs, with a furrow; getting up in steps with a hand from beside (`DragLook`, `DragTrail`, `PlayerActs`)
- [x] 13. Quick chat has gestures (`ChatGesture`)
- [x] 14. A heavy find hauled alone and held up by two (`HeavyLook`)
- [x] 15. The dominoes' table (`DominoTable`; `tools/art/people_things.py` and `.txt`)
- [x] 16. The smugglers' boat comes in and goes (`LanchaTrip`)
- [x] 17. `test_la_gente_tambien.gd`, `_solo.gd`, `_net.gd`, `test_people_things.py`; the tests of a-bordo, la-cola and los-otros-balseros say the new rules
- [x] 18. Watched in the running game, each piece beside a film of how it was before
- [x] 19. Frame cost measured (below)
- [x] 20. Rock, paper, scissors and a badly thrown thing are seen in the bodies (`DuelGesture`, `DuelHand`), with `test_la_gente_juega.gd`; companions ask with their bodies
- [x] 21. The batter waits for a pitch, the ball spins, trails and lands (`BattingStance`, `BallFly`), and the guard rows a friend back (`DinghyDrop`), with tests in `test_la_gente_juega.gd`
- [x] 22. The dead player's crab digs in and out, carries whole things, dances and wades (`CangrejoLook`), in `test_la_gente_juega.gd`
- [x] 23. A third reading, by somebody who had not written it: a look that leaves stops listening to the session, a queue that went before you came is not seen to go, the lancha's near side keeps its place, and a stone goes to the animal it hits on a joined copy too; tests in `test_la_gente_tambien.gd` and `test_la_cola.gd`
- [x] 24. What a companion gives (`vale-la-pena`) is seen: `CaringHand`, `TendMark`, the find that leaves the hand (`WorldItem.hand_px`) and Papo at the leak (`AboardLife`), with `test_lo_que_dan_solo.gd`

## Frame cost

One step of each look, headless, the mean of 3000, on the shared four-core test machine with other work running (load 14), so these are upper bounds:

| What | µs a frame |
|---|---|
| A companion, standing / walking | 92 / 111 |
| A neighbour | 25 |
| A soldier, standing / running | 29 / 38 |
| `PlayerActs`, for each player | 9 |
| The table with nobody at it / with a game | 1 / 3 |

Three companions, three soldiers, four players and two neighbours come to about half a millisecond.
