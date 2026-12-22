# Proposal

## Why

Every creature's look was worked out every frame wherever it was. On the biggest reef at night with four players that is 73 creatures and 2.6 ms a frame, and few of them are on any one screen.

## What Changes

A creature more than 96 px outside this peer's screen works its look out eight times a second instead of every frame, each at its own moment. One on the screen or near it is drawn every frame, as before. Nothing in the simulation, the sounds or the tells changes.

## Capabilities

### Modified Capabilities

- `art-pass`: looks out of the picture.

## Impact

`scenes/creatures/creature_look.gd`; tests in `test_fuera_de_cuadro.gd` (one offline screen).
