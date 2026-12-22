## Why

A first-time player pass over the new set pieces found prices nobody could read before paying:

- The radio contest's one call takes the VHF radio for good; the prompt said only "Llamar a la emisora".
- Cutting the queue costs 15 Salud; its label said "con bronca". The wedding "at the end of the day" is always 12 hours away.
- The prompt cut any line past 30 glyphs. "Quedarte a vivir aquí (se acaba el viaje)", the hold that ends the run, lost its last word, and so did the promise's "(it costs you Health)", the turtle who will not carry you, and five more.
- A refusal of two full rows was gone in 2 s, and its first row was hidden behind the panel that was refused.
- Every prompt of the fourteen island types was read in the running game: drinking at the lagoon or the well showed a bare "[E]", and English said "Look the queue".

## What Changes

- Those labels say the price; the wedding says 12 hours, and its refusal says who is not invited and why.
- A prompt line too wide goes on under itself instead of being cut.
- Drinking says "Beber agua salobre"; the English of the set pieces' prompts and quotes reads right.
- The notice is drawn over the set-piece panel's foot. A notice with no time of its own stays longer the longer it is. An alert still waits 2 s at most behind a refusal.

## Capabilities

### New Capabilities

### Modified Capabilities
- `inventory-hud`: "Prompt placement" and "Refused uses".
- `island-generation`: "A choice says what it costs".

## Impact

`interact_prompt.gd`, `hud_notice.gd`, the callers that passed the old 2 s, three set pieces' labels, one prompt label. No number of the simulation changes.
