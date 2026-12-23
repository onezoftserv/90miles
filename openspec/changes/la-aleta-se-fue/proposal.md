# Proposal: la-aleta-se-fue

## Why
Found on 2026-12-23 while playing the last crossing in four windows: when the reef shark a crossing has warned of is gone before its pass, the crossing prints a script error on every step (247 in one crossing) and the step is cut short there.

## What Changes
- A warned shark that is dead before its pass brings no pass, and nothing breaks. That is what players already got, by accident.

## Impact
- Code: `scripts/crossing/creature_threats.gd`. No numbers change. The same alone and in a party.
