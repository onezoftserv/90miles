# Proposal: art-carriers

## Why

The escape routes built on 2026-12-11 and 12 (`dolphins`, `fishing-boat`, PR #164; `turtle-route`, PR #165) draw their carriers as placeholder shapes (`RouteSighting._draw`: three triangles, a hull and a stick, a polygon shell), and a turtle or fishing boat crossing draws the raft's deck, because `CrossingDeck` knows only the raft and the car. The raft locker and stove of `el-cajon` (PR #160) are coloured rectangles too. Every other actor and structure in the game is pixel art in the "GBA tropic" direction.

## What Changes

- **New art, drawn in code** by `tools/art/carriers.py` in the master palette, rimmed by family (actors in black, structures in the dark tones), with its SpriteFrames:
  - `creatures/dolphin.png`: a dolphin's back breaking the water, side-on, six 24x16 frames (SURFACE: ripple, rise, arc, blow; DIVE: sink with the fluke, splash).
  - `creatures/fishing_boat.png`: the fishing boat side-on under its lamp, four 64x32 frames (LAMP: a 1 px bob, the lamp bright and dim).
  - `creatures/turtle.png`: Vieja the loggerhead from above, 64x32 (CAUGHT in a ghost net, flippers pulling; SWIM).
  - `structures/turtle_deck.png`: Vieja as the crossing's deck, whole, worn (scuffed shell) and breaking (a cracked shell, half-shut eyes), four swimming frames each.
  - `structures/boat_deck.png`: the fishing boat from above, bow north, 64x72, whole, worn and breaking; its open middle deck lies under the 4x2-tile deck rect, the hatch forward and the wheelhouse aft.
  - `structures/raft_locker.png`: el cajón, empty, some (a cloth caught under the lid) and full (the lid open on a heap).
  - `structures/raft_stove.png`: el fogón de lata, out and a three-frame flicker; the pot (Caldero) still sits on its rim.
- **`RouteArtData`** (`route_art.tres`): the carriers' frames, the pod's offsets and phases on the beach and on the crossing, water rows. Data, so a new carrier's look is a resource row.
- **`SightingLook`**: every `RouteSighting` gets a `Look` child that draws its carrier (the pod out of step, the boat bobbing, Vieja in the net until freed, then swimming). `route_sighting.gd` loses its placeholder drawing and adds the child; nothing else in it changes.
- **`CrossingDeck`** picks the deck by vessel: Vieja on the turtle route, the boat on the boat route, the car, else the raft; a frame with several pictures loops on the peer's clock; a taller frame takes its own water row (`StructureArtData.deck_water_rows`).
- **`CrossingPodLook`** (`Pod` in `crossing.tscn`, under the deck): on a dolphin route the pod surfaces round the swimmers.
- **`RaftLocker` and `RaftStove`** draw their frames (`StructureArt.locker_frame`, `StructureArt.loop_frame`).

## Solo

Art only: nothing here changes what a player can do, so solo plays exactly as before. `test_carrier_art.gd` runs with one offline player: the deck picks Vieja and the boat, Vieja's look follows her care, the locker's frame follows its slots, the stove draws lit and out.

## Out of scope

- The turtle nest set piece and the ghost net POI (turtle-route's out of scope list).
- A night tint for the boat's lamp glow (the sky's lighting already darkens the scene).
- Leak marks and paddles on Vieja and the boat stay as the crossing draws them on any shared deck.
