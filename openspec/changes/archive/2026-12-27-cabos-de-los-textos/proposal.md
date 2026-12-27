## Why

The big text change (#702) was read with a phone in mind once it was joined with everything else. All the phone's tests pass on it, and three small things slip through, each at an unlucky moment:

- At 30 pictures a second a phone looks at the bars in one picture and lets the body speak in the next (`telefono-humilde`). About half the time the notice that says "'tás viendo visiones" does not wait for the sunstroke's own words, as `la-ultima-lectura` asks, and both are up together.
- A companion who got hungry with the guard on the beach is to say so once they have gone (`lo-que-acaba-de-pasar`). A run put away in between forgets that it is still to be said, and the companion never does.
- Who cannot speak reads an island's landing line in the notice row, which holds two rows of letters. With the large letters, the only ones on a phone, a line of three rows loses its end: "It goes for lone swimmers, and".

## What Changes

- The visions' notice lets one look of the HUD go by when they come with a sunstroke.
- A kept run remembers a hunger still to be called out.
- A landing line longer than two rows turns its pages in the notice row.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `ui-shell`: "The visions wait on a phone too" and "A long landing line turns its pages" are new.
- `npcs-dialogue`: "A kept run remembers what is still to be called out" is new.

## Impact

- A few lines of `RunHud`, `VariantWatch` and `RunSnapshot`. On a computer the visions' notice that comes with a sunstroke is looked at one frame later, which nobody sees. Runs kept before go on as before.
