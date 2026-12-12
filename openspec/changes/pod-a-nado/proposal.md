# Proposal: pod-a-nado

## Why

The dolphin route's riders swim the whole crossing with the pod ("no shark comes near inside the pod"), but the crossing draws nothing but the swimmers: the pod shows only at the sighting (#168). The other carriers are drawn on their crossings (the boat's deck, La Vieja's back).

## What Changes

- **`CrossingPodLook`** (`Pod` in `crossing.tscn`, z -21, under the deck and the riders): on a DOLPHIN_POD route it draws the sighting's pod frames (`SightingArt.dolphin_pod`, POD_SWIM) at `SightingArt.crossing_pod_offsets` round the deck's centre, each out of step by `crossing_pod_phases`, on the peer's own clock. Nothing on any other route.
- **`SightingArt`** gains `crossing_pod_offsets` and `crossing_pod_phases` (data: two pods, west and east of the swimmers).

## Solo

Drawing only; nothing a player does changes. `test_pod_a_nado.gd` runs with no peer.

## Out of scope

The pod reacting to a shark beat or a squall (the route's rules already keep sharks off).
