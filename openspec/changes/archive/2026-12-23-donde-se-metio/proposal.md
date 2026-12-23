# Proposal: donde-se-metio

## Why
Seen on 2026-12-23 in two real windows: when the coast guard rows a friend away, the one who is left reads nothing about it in the crew list, just two full bars and nobody on the island. The one taken reads how long it lasts; whoever could wait, or go on working meanwhile, does not.

## What Changes
- The crew list says "Preso" in red for a friend the guard has, with the seconds until they are set ashore again.

## Impact
- Code: `scenes/ui/run_hud.gd`, `scenes/ui/teammate_block.gd`, one line in `locale/en.po`. Drawing only.
- Solo has no crew list.
