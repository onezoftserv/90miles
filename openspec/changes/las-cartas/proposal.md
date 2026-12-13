# Proposal: las-cartas

## Why

The compass carries STEER and the charts carry NAVIGATE_STREAM and REVEAL_LAYOUT (content-batch-4). Nothing reads those capabilities: the drift (`CrossingDrift.is_navigator`) and the Gulf Stream route (`gulf_stream.tres`) check the item ids `compass` and `charts` instead. `TASKS.md` lists them under "Gear capabilities nothing reads yet" and in the todo-aparece follow-ups ("Then: the compass, charts and shovel-oar capabilities"; the shovel-oar is `la-pala`). CLAUDE.md asks for data, not code: a new tool that steers (a sextant, a hand GPS from a yacht vault) should count without a script or route edit.

## What Changes

- **The navigator reads capabilities.** `DriftTuning.navigator_capabilities` (STEER and NAVIGATE_STREAM) replaces `compass_item_id` and `charts_item_id`. A rider carrying an item with each capability is a navigator, and the push is cancelled while they are aboard.
- **The Gulf Stream reads capabilities.** The route needs a sender with STEER and NAVIGATE_STREAM (HAS_CAPABILITY) instead of the two item ids, and a player with NAVIGATE_STREAM finds it. The island still lays the compass and the charts (`island_finds`).
- Nothing changes for players. Only the compass steers and only the charts read the stream. The secret broken compass and the map without north carry neither and still never count.
- REVEAL_LAYOUT stays unread. It waits on a map view that shows an island's places.

## Capabilities

### Modified Capabilities
- `crossing`: "Riding a current" reads the navigator's compass and charts as capabilities.
- `escape-routes`: "Ride the Gulf Stream" reads them the same way.

## Impact

- `DriftTuning` and `drift_tuning.tres`, `CrossingDrift.is_navigator`, `gulf_stream.tres` (three conditions).
- Test: `test_las_cartas_solo.gd` (1 player, offline):
  - a stand-in item that carries STEER (and is not the compass) counts with the charts, for both the drift and the route;
  - the compass alone, or the charts alone, does not count;
  - the secret pieces never count.
- The existing Gulf Stream, drift and tarp-sail tests run unchanged.
- No new item, art, autoload or network message.
