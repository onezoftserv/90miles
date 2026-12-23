# la-otra-salida

## Why
Every way off the islands was taken by hand, key by key. With the lighthouse keeper's rowboat bailed out, both oars carved and "Zarpar en el bote" on the prompt, the goal row still read "Arma la balsa: 0/2 cámaras", and its arrow led away to the raft. The same for the stranded launch, the skiff, the almendrón and La Vieja. Whoever walked off to look for four nails had nothing on the screen that said nails; it said tubes, for a raft they no longer needed.

## What Changes
- With no raft begun, a boat or an animal somebody has begun to free, feed or mend is the goal: "La lancha: 1/4 clavos", then "Lleva to' pa' la lancha".
- With no raft built, one that is ready to leave is the goal: "Vete en la lancha". It waits for the hurricane and for the dark as the raft's does.
- The arrow leads there instead of to the raft.
- Setting off takes the island's hints and the player's bubble off the screen: "La flecha al lao de la balsa dice pa' dónde" and "Una cangrejera" were still up in the open sea.
- A raft with a sail says at the launch whether there is a breeze for it.

## Capabilities
### Modified Capabilities
- `ui-shell`: the goal row and its arrow follow another way off.

## Impact
`objective.gd`, `way_out.gd`, `run_hud.gd`, `interact_prompt.gd`, `route_words.gd`, `notice_pages.gd`, `coop_session.gd`, `crossing.gd`, `hud_text.gd`, `hud_text.tres`. Read from what every peer already has; nothing new is sent.
