## Why

Solo is a first-class mode, but much of the Spanish spoke to a group. Marisol told a lone player "Me voy con ustedes" and a minute later "te da las gracias"; Rosita sent one person to bed with "acuéstense"; the HUD asked one castaway "¿Lo saludan o se esconden?". In English none of it showed, because "you" is one or many. The capture scenes already have a line for one and a line for many: the rest of the game had only the second.

## What Changes

- About 90 Spanish texts speak to one person: *tú* (Caridad: *usted*). In co-op every player reads the notice or holds the conversation on their own, so the same words serve both.
- Lines that truly speak to several stay: the variants for a party, the guards' loudhailers, El Chino's sign-off, the chair that a whole party must agree on.
- Caridad gives her medal "de maestra a maestro", which is true for a lone Maestro and for a party that has one.
- A few English lines follow where the Spanish changed its meaning.
- On the Recuerdos page the button of a chosen "Medalla de la Caridad" lost its tick in Spanish; the column is wide enough now.
- A test reads every line a lone player can hear and every notice.

## Capabilities

### New Capabilities

### Modified Capabilities
- `npcs-dialogue`: a requirement that one person is spoken to as one person; the two requirements that quote a changed line.
- `crossing`, `escape-routes`, `survival-meters`: requirements that quote a line quote its new words.
- `ui-shell`: a chosen keepsake's button is whole.

## Impact

`game/resources/**/*.tres` (text fields only), one width in `recuerdos_screen.tscn`, and the tests that quote changed lines. Nothing in the simulation changes and nothing new crosses the network.
