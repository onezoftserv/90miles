# Proposal: la-cruz

## Why

A death in a run is a line in the summary and then it is gone. The place where it happened looks like any other sand. The crossing this game is about is marked, in life, by the people who did not finish it; the game can say so quietly, without statistics. And a solo player, who has nobody to be remembered by, can be remembered by their own next run.

## What Changes

- **A death leaves a place.** Where a player dies on land, a cross stands at once on that cell: the kit's two crossed sticks, with one handwritten epitaph from a pool of six (Spanish first, English beside it). The epitaph names nobody and says nothing about how they died. A death at sea or in the water leaves no cross.
- **It can be visited.** The cross is a place: it carries the `cruz` aura (a little Ánimo and company at night within 3 tiles). Looking at it opens the epitaph as a sign note; when a teammate puts the note away, one line is written in their libreta, once per cross.
- **Solo: it waits in the next run.** When a run of exactly one player ends in death, the profile keeps the cross: the island (its layout and number), the cell and the epitaph's id. No name, no cause, no count. In the next run it stands on that island, on its cell if that is still land, else by the shore. Reading it writes a line in la libreta from a pool of its own, and the profile lets it go: it waits for one run only. A later death replaces it.

## Solo

The profile half is the solo design. A solo player cannot visit a teammate's cross, so their own last balsero's waits for them instead. The tests are 1 player, offline, through the shell, with the profile in a scratch folder (`UserTmp.path`).

## Calls made without the owner

1. The cross appears at once, with nobody shown building it. The alternative (a teammate must build it) would leave most deaths unmarked.
2. The cross does not hold the dead player's items; their inventory stays as it is today. The study's "holding their items" is a separate change (it touches dropping and looting).
3. In co-op the host's profile cross also stands (the host tells the clients, like any cross), and any player may read it; only the host's profile lets it go.
4. A death in the water leaves no cross in co-op; solo, the profile keeps one "by the shore" for the next run, because a lone balsero has nothing else.
5. At most 16 crosses stand on one island.
