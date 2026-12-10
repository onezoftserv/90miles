# Proposal: fe-en-la-orilla

## Why

Every other bajón in the game punishes low Ánimo. The DST study's "Fe en la orilla" row turns it round for the one moment hope is most dangerous: the last crossing, when the party wants so much to see Florida that some of them do. It gives the last crossing a beat of its own, and gives a tired, sober teammate something only they can do: say "those are not the lights".

## What Changes

On the run's **last crossing only**, between 55 % and 85 % of its length:

- **The true shore.** A low dark line with steady warm lights stands on the horizon dead ahead, on the line the vessel sails. Every rider sees it, and it stays until the landing.
- **The false lights.** Brighter lights stand 5 tiles off to one side (east on some crossings, west on others) and flicker. A rider sees them only on their own screen, and only while their Ánimo is 80 or more (hope) or they are seeing things. A teammate without the effect sees only the true shore.
- **The course mark.** A small caret under the lights a rider trusts: under the false ones for a rider who sees them, under the true ones for anyone else. This is the hint that leans.
- **The cost.** Nothing pulls the raft. If the riders paddle it 2 tiles or more off the line on the false lights' side, the crossing's clock runs at 60 % while it stays there: the journey strip slows, and the sun, thirst and the leaks get that much longer to work. After 6 s off course every rider reads one line: "Esas luces no se acercan na'. Las de verdad no parpadean." Steering back inside 2 tiles ends the cost at once.
- The most a crossing can lose is the window itself: at the longest crossing (120 s) following the false lights for all of it costs 24 s.

## Where it is decided

The crossing has a real lateral mechanic (paddling east and west of the line, `CrossingSteer`, host-authoritative), so the cost is host-side and uses it: the host's clock slows while the host's lateral position is off course. There is no new drift force: the false lights never move the raft, they only tempt the riders to. The lights themselves are client-side drawing, each peer for its own player. Every peer works the window, the side and the cost out from what it already has (the last-crossing flag of its island keeper, the plan's length, the synced lateral position), so nothing new is sent, and a late joiner draws it right.

## Solo

Exactly 1 player, offline, gets the same beat with nobody to correct them: a hopeful lone balsero sees both sets of lights and must tell them apart alone (steady and dead ahead, against flickering and off to one side). Holding the course costs nothing; a solo crossing held on the line ends exactly on time. The line after 6 s off course is the solo player's teammate.

## Numbers (provisional, all data: `fe_tuning.tres`)

| What | Value |
| --- | --- |
| Window | 55 % to 85 % of the last crossing |
| Sees the false lights | Ánimo 80 or more, or seeing things |
| False lights' lane | 5 tiles off the line |
| Off course | 2 tiles or more, on their side |
| Clock while off course | 60 % |
| Line after | 6 s off course |
| Lights per shore, flicker | 5, 7 changes a second, about 60 % lit |

## Calls made without the owner (review after playing)

1. No automatic drift. A force that moved the raft by itself would also change every lane dodge on the last crossing and the run bot's balance; the choice is left with the paddles, and the cost with the clock.
2. High Ánimo is what deceives, as the study's row says; middling Ánimo sees clearly. A player kept at high Ánimo by a good run is the one at risk.
3. The cost is time, not damage: the last crossing is already the longest and hardest.
4. The words are a draft for the owner's voice pass.
