# Proposal: la-hazana

## Why

The libreta writes a line per island and per person met, but nothing the party does gets written: killing the reef's boss reads the same as walking past it. Don't Starve Together's players remember their first Deerclops because it marks the world (the eye, the skeleton); our run's record is the libreta, so a feat belongs there.

## What Changes

- `FeatLines` (`resources/feat_lines.tres`): a handwritten line, es and en, per feat: `kill_el_tigre`, `drive_off_el_tigre`, `kill_morena`, `break_picua`.
- `CoopSession.tell_feat(key)` (host) sends `hear_feat` to every peer, which writes the line in its own libreta once a run (`LibretaKeeper.note`, key `feat_<key>`) and shows it on the libreta card.
- Hooks: every kill tells `kill_<creature id>` (only kinds with a line write one); the tiger's drive-off tells `drive_off_el_tigre`; a barracuda school that breaks tells `break_picua`.

## Solo

`test_la_hazana.gd` has exactly one player, offline.

## Calls made without the owner

1. Four feats to start, one per new creature of this pass that has a memorable moment; crabs and gulls are no feat.
2. Once a run each: the second moray is not news.
3. Every peer writes it, also a player who was not there: the party did it.
