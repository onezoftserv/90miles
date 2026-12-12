# Tasks: coop-party-run

- [x] `coop_full_run.gd`: `--party`, `--slot`, `--resume`; tasks handed out by the host; per-client snapshots and comparisons
- [x] Client 3 joins on island 2; client 2's program killed on island 4 and started again
- [x] The raft's locker and stove fitted, stowed, lit; the locker's cocos taken out after the crossing by the late joiner
- [x] The fishing boat, the dolphins and the turtle (a split party) on the islands that offer them
- [x] Profiles written per process; keepsakes, boosts, carried XP and the Experiencia level checked in the run and at the summary
- [x] `tools/net/coop_full_run.sh` starts the party and restarts client 2; CI plays a party of four with seed 1
- [x] Fix: a crashed client takes its player back in a full party; a fifth player is told the party is full (`test_coop_reconnect.gd`)
- [x] Fix: a launched raft drops a late message instead of logging an error (`test_el_cajon_net.gd`)
- [x] Fix: the creature cues pass over a raft stove freed since their last scan instead of casting it (`test_creature_sounds_solo.gd`)
