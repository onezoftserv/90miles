## Why

Players filmed whole runs with all of the new motion in (2026-12-27). Five times the picture had something to show and a text was in front of it, or a press did more than it said: the button that gets a sleeper up also took the pot off the fire, and the hurricane took the raft under a joke about thirst, with the order to take cover six seconds late.

## What Changes

- **The press that wakes only wakes.** Whatever button gets a sleeper up does nothing else until it is let go: it takes nothing, opens nothing, uses, gives and strikes nothing, picks no slot and puts no page away. A window left open (a bench's list, a talk, a sign's note) closes as its player lies down instead of taking that press. The host keeps to it too, for a guest as for itself. A gamepad's trigger wakes like any button.
- **The prompt walks through nobody.** Where its way from one place to the other lies over a player's body it is there at once. A job that goes on by itself after a tap no longer throws the prompt down and up around whoever stands there.
- **No words over closed eyes.** No bubble is drawn while the picture darkens, is dark or clears: the sleeper's picture went through its letters. A warning cut short by a nap is said when they are up, and the prompt is drawn once the picture is clear. A page of the libreta waits for the light too, with the reading time it has left.
- **What changed is not written on the eye.** "Sin veneno" starts above the mark that fills over the head as somebody sees the player.
- **The storm goes first.** As the hurricane comes in, a line that does not warn fades, nobody speaks of a meter, and what is taken is seen; the order comes right after it, and the rest is said after that, a thought that waited behind a warning among it.

## Impact

- Specs: inventory-hud ("No prompt for who rests", "The prompt walks to its place", "The prompt steps aside while the player works" modified), ui-shell ("Eyes closed", "Telling the hurricane" modified, "No words over closed eyes" new), art-pass ("Thoughts wait while something hunts" modified), survival-meters ("Change floats over the body" modified), player-movement ("The attack button" modified).
- Code: `PlayerInput`, `RestKeeper`, `PlayerBody`, `CoopSession`, `InventoryStrip`, `QuickChatWheel`; `CraftList`, `HudHoldPanel`, `NpcTalkPanel`, `SignNote`, `SuertesRow`, `LibretaCard`; `PromptMotion`, `InteractPrompt`; `SpeechBubble`, `ChangeFloats`, `RunHud`; `HurricaneWatch`, `MeterVoices`, `HeldThoughts`, `OwnVoice`, `AlbumKeeper`.
- One rule changes on the host: who rests takes, holds and strikes nothing, and a press that is down as they get up is spent. Work that goes on by itself beside a sleeper goes on as before. The rest is drawing. No text, sound or number is new. With one player offline the same.
