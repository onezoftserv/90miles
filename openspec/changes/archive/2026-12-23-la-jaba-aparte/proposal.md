## Why

What the host sends of a player, twenty times a second, is 736 bytes, and 420 of them are what is in their bag, slot by slot, which changes once in a while. Each friend is sent everybody's. With four players that is the greater part of what the host's line carries, and the upload is the weak side of a home's line: the friend with the oldest one could not host.

## What Changes

- The bag goes in a message of its own: at once when something in it changes, said again for 0.4 s in case a packet is lost, and after that twice a second.
- Everything else about a player (where they are, their bars) goes on as before.
- **Solo**: nothing is sent, as before.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `coop-networking`: ADDED "The bag is sent when it changes".
- `net-platform`: ADDED "What is sent of a player is in the stamp".

## Impact

`player.tscn` (a second synchronizer, `BagSync`), `player_net.gd`. The bag's own form (`Inventory.to_net`) does not change. `net_version.gd`: two builds of different numbers never met, but a copy run from the source meets a build by its stamp alone, and the stamp did not see a change like this one; now it does, so they are told that they are different builds instead of breaking half way in.
