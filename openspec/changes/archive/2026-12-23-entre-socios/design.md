# Design: entre-socios

*Entre socios*: among partners. *Socio* is what one Cuban calls another who is in on it with them.

## Decisions (each with its reason)

- **D1 Read, not sent.** Every peer already has the ropes ("ropes" in the play state), the tow (`RaftTow`), the throw (`show_tossed`), the game's RPCs and the arrival. Nothing new crosses the network. `Suertes` gains a local signal, because its RPCs left no trace that a listener could read.
- **D2 A pull about every second, and sooner with two.** Eight seconds alone is seven pulls, three seconds together is five. Fewer reads as nothing happening; more is a rattle, and a storm is long. Letting go and taking hold again does not start the count over.
- **D3 A rope is made fast once.** A guest's own clock draws the pull on, and the host's word may put it a hair back, so the knot is only heard again after the rope has been half slack.
- **D4 The blow stays a blow.** The hit on the hull sounds as before, and the ropes answer over it. What the crew hears is both: it hurt, and the work paid. Not over the blow that breaks the raft: there the work did not pay.
- **D5 The tow creaks every 7 to 13 seconds.** It says the raft is still there, which is all a glance astern would. A loop would be one more thing under the motor.
- **D6 A throw is everybody's.** It was heard by two. A coconut on somebody's head is a joke for the whole beach, and the others hear it 6 dB softer, from its side. The bonk comes when what fell is seen to land, a third of a second after the throw, and the complaint comes after the bonk. Whoever catches hears one thing, the clap: the pick-up blip would come while the coconut is still in the air.
- **D7 The game keeps its secret.** Nothing is heard when a player chooses, or the other would know they have. The hands sound when both are shown.
- **D8 The trombone laughs, and not at a death.** It is a chore that was lost: a carafe of water. Nothing here plays for anybody down, dead or gone.
- **D9 Somebody new is news to everybody**, wherever they stand, so it is not placed by distance, only by side.
- **D10 No voices.** "¡Ahí te va!" stays written. Voices are for v3.

## Reference games

- **Don't Starve Together** (wiki "Emote"): friends do things to one another that change nothing in the rules. Borrowed: they are worth a sound of their own. Rejected: a sound for each gesture on a list.
- **Shattered Pixel Dungeon** (`Item.java` `throwSound()`: one short swish for anything thrown, softer and higher than a missed blow; `MissileSprite`, after which the hit has its own sound): borrowed, two sounds for a throw, and the second one when it gets there.
- **Dungeon Crawl Stone Soup** (`throw.cc` `_throw_noise()`: a launcher's shot makes a noise at the shooter's place, with words only for whoever does not see it; what is thrown by hand makes none where it leaves, and only a heavy missile, by its `beam.loudness`, makes one where it lands): borrowed, a sound has a place, is heard around it, and the landing is worth one of its own. Rejected: noise in the rules, since friends throwing a coconut should not call the guard.
- **Brogue CE** (`Rogue.h` `heardCombatThisTurn`: distant combat is told once a turn, however many blows): borrowed, work that goes on is told now and then and not at every step of it.

## Solo

One offline player pulls ropes and tows their raft, and hears both. There is nobody to throw to, to dare or to come aboard, and none of that is heard.

## Risks

- **A sound for a chore can tire.** The pull is in the softest tier with three takes, and has no caption.
