## Why

A first-time player lands with a raft too worn to sail, stands at it and reads "Zarpar en la balsa" with "La balsa no aguanta otro viaje." The button does nothing there. The list that mends it opens only from one side. Once the mend is laid and they come back with the rope, the same button may send them to sea with the mend undone. Choosing "Remiendo" puts nothing in, a press on a site says nothing about what left the bag, and a press with the wrong things is silence. "Falta: Cámara x2" does not say that one of them is already in the bag, and the raft's list lights rows nobody can do yet.

## What Changes

- A raft that will not take another trip answers with its list, "[E] Arreglar la balsa", from anywhere on the raft as she is drawn and from any side of her. So does her building site. The prompt still says why: "La balsa no aguanta otro viaje: primero el remiendo."
- A job laid on the raft has the button before the launch for whoever can take it further, from any side. Whoever can do nothing for it can still sail, and gets the materials back.
- Choosing a job in the raft's list puts in at once what the player has for it.
- A press on any site or raft job says what went in, "Pusiste: Madera de la costa x4, Cámara x1, Soga x1", with the sound of a thing set down. With nothing it needs: "No traes na' de lo que falta." and the refuse sound. Only the player who pressed reads it.
- "Falta" lines say what the player carries: "Falta: Cámara x2 (traes 1)".
- The raft's list dims what the player does not have the materials for, as the workbench's list does. On a raft that will not sail it also refuses such a row, but for the mend, so nothing laid for nothing can keep the mend out.
- The manual's pages and stand are laid clear of the whole raft, not only of her row.
- The raft's list no longer closes by itself when it is opened from the raft's far end.

## Impact

- Specs: `escape-routes`, `inventory-hud`, `player-movement`, `island-generation`, `crossing`.
- Code: `raft_point.gd` (new: the raft's three points say who has the button), `raft.gd`, `raft_bed.gd`, `raft_job.gd`, `build_site.gd`, `heavy_loads.gd`, `interactable.gd`, `interaction_picker.gd`, `coop_session.gd` (one message to the player who pressed), `interact_prompt.gd`, `craft_list.gd`, `run_hud.gd`, `put_in_line.gd` (new), `hand_sounds.gd`, `manual_puzzle.gd`, and the HUD's and the crossing's texts.
