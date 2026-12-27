# Un sí es un sí

## Why

Pull request 742 was read against what the game does. Most of it holds. Eight things did not, and the plainest is this one: on the last cay Tomás asks to stay, you pay 20 Ánimo for his "'Tá bien, cojones. Voy, y hasta en balsa", you put the run away for the night, and when you go on with it he asks to stay again. The Ánimo was still gone. The "yes" was not there.

The others are words that hold for the person the line was written for and not for the next one:

- Talked round, and with the piling's board read afterwards, Tomás still ended with "Yo me quedo en mi pilote".
- Marisol said "Si me caigo, me voy pa'l fondo" of the dolphins, which nobody rides: whoever goes swims behind them.
- Under Garrido's eye, Ramón sent whoever already held his four traps out to haul them, and taught an old acquaintance the salting as if they had just met.
- The smugglers thanked for a contribution, and El Chino told of the robbery, when there was nothing in the bag to take.
- The señora of the cay offered water for a story to a friend who came when the three were told and the water was gone.
- After their tubes were taken, los del motor shouted "¡Ahí 'tá quien se llevó las cámaras!" at whoever they saw first, who may have been the friend who took nothing.

## What Changes

- A companion talked round on the last island stays talked round in a kept run gone on with. One that nobody insisted with asks again, out loud.
- `tomas_sign_el_pilote_3`: "¿Y entonces pa' qué me apuran? En ese pilote me cabe el sillón." / "Then why are you rushing me? My rocking chair would fit on that piling."
- Marisol has `refuse_dolphins`, with the two lines she already had for a swim.
- Ramón under the inspector's eye: an offer for whoever holds the traps, and a thanks for whoever knows him, with and without the red tide.
- The smugglers and the bale's owners have a line for a robbery with nothing to take, and that robbery leaves no mark on the run.
- The señora has a greeting for when her three stories are told.
- Los del motor shout about their tubes, not about who stands there.

## Impact

- Code: `run_save.gd` (`_companions`), `companion_keeper.gd` (`_arrived`), `smugglers_keeper.gd` (`_step_robbery`).
- Texts: `tomas_talk.tres`, `marisol_talk.tres`, `ramon_talk.tres`, `lancheros_talk.tres`, `lancheros_del_fardo_talk.tres`, `senora_del_cayo_talk.tres`, `los_del_motor_talk.tres`.
- Specs: `core-services`, `npcs-dialogue`.
- No number of the difficulty moves, and nothing new goes over the network.
