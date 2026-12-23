## Why

Friends can now haul on the raft's ropes together, throw each other a coconut, settle who goes for the water with rock, paper, scissors, turn up as a stowaway in the middle of the sea and tow their raft behind a boat. All of it is drawn, and none of it makes a sound of its own: the throw is the swing of a machete, only for the two it concerns, and the rest is silent. These are the moments people laugh at, and a laugh needs its noise.

## What Changes

- **The ropes**: a wet creak for each pull of the hands, faster with two; the knot that makes a rope fast, with a hum like a double bass; and, when tight ropes take part of a blow, a boing and the ropes flopping down slack.
- **The tow**: the raft behind the boat takes the rope's weight now and then, with a groan and water under its bow.
- **Throws**: heard by everybody near, from the hands it leaves; a clap of palms where it is caught, or a hollow bonk on the head of whoever was busy, and it hops away.
- **The hand game**: the dare, the three beats of the fist, the two hands shown, a muted trombone for whoever loses and goes for the water, and a shrug when nobody wins and both go.
- **Somebody new**: a head knocks on a plank under the tarpaulin when a stowaway comes out; otherwise tun tun, tun tun, as a neighbour knocks who will come in anyway.
- Thirteen new sounds, nineteen files with their takes, all synthesised here.

## Impact

- Specs: `audio`.
- Code: `SeaSounds` (ropes and tow), `CompanySounds` (throws, game, newcomers) and their numbers; `Suertes` says on every peer what moment a game came to (`told`, a local signal, nothing new is sent); `CoopSession.show_tossed` no longer plays the swing itself, and whoever is hit complains when it lands and not before. `RunSounds` leaves out the pick-up blip for what was thrown, and `HandSounds` no longer hears a tool break because it was thrown on its last use. Nothing in the simulation changes.
