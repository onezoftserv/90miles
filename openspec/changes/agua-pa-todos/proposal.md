# Proposal: agua-pa-todos

## Why

The harsh review of 2026-12-12 (main 8edb713, finding 8) found that Dayana and El Chino die of thirst about 1,200 s after they join, and nothing a player does can stop it. Their companion block has `flask_max = 0`, so `CompanionVitals.step` drains thirst at the players' base rate with no swig, and at 0 thirst their health runs out. Their badge says "Tiene sed", but no item, prompt or talk gives them water: the badge asks for something the game has no way to hand over. Papo, the first companion, has a flask the party fills; the two later companions copied his meters and not his flask.

A companion who dies on a clock is a countdown, not a teammate, and it teaches the player that the badge lies.

## What Changes

- **Dayana and El Chino carry a flask.** 60 units, full when they join, a 20-unit swig at or under thirst 60, as Papo's (100 units) does. A party member holding water (a coconut 30, a cup of rain 50, still or well water 60, suero 60) gets "Darle agua a Dayana" and the hold pours one in. They take no rum: the rum is Papo's.
- **A flask need not carry an aura.** A flask whose full or dry aura is empty leaves the companion's own aura on, so Dayana and El Chino keep the party company with a full or a dry flask, and El Chino's fear still comes first. Papo's dry flask still sinks Ánimo.
- **Their flask lines.** Each gets lines for the flask filled, a full flask and a dry one, in their own voice, Spanish first with English.
- **The badge asks for the flask** ("El pomo vacío") once it is dry and before thirst bites, as Papo's does.

Without water from the party, a full flask carries them to about 1,800 s instead of 1,200 s. With it, they last as long as the party can spare a cup.

## Solo

Works with exactly 1 player, offline: companions are the host's and a lone player is the host. A lone player fills the flask with the same hold. 1-player tests in `test_agua_pa_todos.gd`.

## Capabilities

- Modified: `npcs-dialogue` ("Papo's flask" becomes "A companion's flask").

## Impact

- Data: `npcs/dayana.tres`, `npcs/el_chino.tres` (flask), `dialogue/dayana_talk.tres`, `dialogue/el_chino_talk.tres` (flask states).
- Code: `CompanionVitals.aura_of` falls back to the companion's own aura; doc comments in `CompanionData`.
- Tests: `test_agua_pa_todos.gd` (new), `test_dayana.gd` (the flask), `test_dayana_solo.gd` and `test_el_chino_solo.gd` (a death by thirst empties the flask first).
