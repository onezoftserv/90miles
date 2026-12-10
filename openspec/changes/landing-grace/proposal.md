# Proposal: landing-grace

## Why

After el-respiro the run bot (seeds 1 to 20) still lost 7 of its 12 lost careful runs the same way: the party lands on the coast cay at night, la cangrejera's warning starts 20 to 60 s later, the party runs for the shallows with no energy, a patrol finds it there, and the capture sends it back to island 1 with no raft. The cause is one line: the raid's wait is counted from nightfall **or from the moment the island is set up at night**, so a night landing, which the launch rule asks for ("sal de noche o con turbonada"), is met by a raid before the party has drunk anything.

A raid is meant to be an event the party prepares for (island-threats: "an announced raid"). A minute after stepping off a raft nobody can prepare.

## What Changes

- **A landing grace.** A raid's warning never starts sooner than 150 s after the island was set up for the party. A party that lands at night gets what is left of its 150 s, or the rolled 20 to 60 s if that is longer. A party that has been on the island longer than that gets the rolled delay, as before.
- **Data.** `threat_tuning.tres` `landing_grace_s` = 150; 0 turns it off.
- The roll is still taken from the run's raid stream in the same order, so a seed's later raids do not change.

## Solo

The same with exactly 1 player, offline; three 1-player cases are added to `test_raid_director.gd`.

## Capabilities

- Modified: `creatures-ai` (ADDED "Landing grace").

## Impact

- Changed: `threat_tuning.gd`, `threat_tuning.tres`, `raid_director.gd` (`age_s`), `test_raid_director.gd`.
- Measured (run bot, seeds 1 to 20): careful solo 16 to 17 wins, careful four 12 to 14, lone rusher 2 to 1.
- Not here: the nest still grows each night, the warning's length and the wave are unchanged, and patrols take no notice of a landing.
