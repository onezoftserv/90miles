## Why

Four runs of two friends were read with the two screens side by side, line by line and second by second. Where both screens speak of the same thing they did not always agree. The guard goes back aboard: one friend reads that nobody was seen, the other that somebody was, because the next sweep reached them in the same word from the host. Yuni says one sentence on her own screen and another over her head on her friend's. Both are told to be the one lookout, and both to light the one fire. One is robbed of everything and the other reads only that a boat left. Yuni, held ashore by the guard, writes in her libreta that the Americans fed her. A friend invites Old Tomás while he is talking to the other, and his window shuts before the line that says he will not get on a raft.

## What Changes

- The guard's return is read as a return on every screen, also when a sweep leaves in the same instant.
- What a player says is the same sentence on every screen, and a friend who joins late does not begin with what the others have just said.
- One friend watches the sea and one lights the fire. In a squall, with no boat out, nobody is told to watch for one.
- Whoever was not robbed reads who was, and that sharing is up to them.
- In a party caught by the cutter, whoever the guard already held ashore does not write that they were on her deck, and Rodríguez says where they were.
- A talk goes on to its last line when its speaker joins the party.
- What a companion told somebody in a talk is not shouted over their head on the same island a minute later.
- A companion whose thirst is what kills it asks for water before food, as its badge does.
- Whoever first talks to Eusebio after he has reported them is told so, and not offered his silence.

| When | Spanish | English |
| --- | --- | --- |
| a friend was robbed | La lancha sin luces dejó a %s sin na' en la jaba y se fue. Comparte lo tuyo. | The boat with no lights took everything %s had and left. Share what you've got. |
| Eusebio, already reported | Buenas. Eusebio, pa' servirle a la Revolución. El detallito no llegó, compañero, y yo ya levanté la mano. | Greetings. Eusebio, at the service of the Revolution. The little something never came, compañero, and I've already raised my hand. |
| the same, to a face he knows from an earlier run | Su página la tengo al día, compañero, y en la lancha ya la leyeron: el detallito no llegó. | Your page is up to date, compañero, and the patrol boat has already read it: the little something never came. |
| and then | Ahora, con un detallito, algo que valga, se me cansa la vista y la bajo. | Mind you, with a little something worth having, my eyes get tired and the hand comes down. |
| Rodríguez, a party caught in two places | El resto del grupo ya 'tá en mi lancha, acabándome el azúcar. Van pa'l mismo cayo. | The rest of the group is already on my boat, finishing off my sugar. You're all going to the same cay. |

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `guardacostas-stealth`: what both screens read as the guard goes back aboard; the scene of a party caught in two places.
- `ui-shell`: one lookout and one fire; the same spoken sentence on every screen.
- `npcs-dialogue`: who was robbed; a talk whose speaker joins; news told in a talk; Eusebio's first talk after he reported.
- `libreta`: the page of the American deck is for who was on it.

## Impact

- Code: `LureWatch`, `ShoreJobs`, `VoiceTurns`, `CoopSession`, `SmugglersKeeper`, `CaptureScene`, `LibretaKeeper`, `NpcTalkPanel`, `NpcKeeper`, `NewsKeeper`, `CompanionKeeper`, `InformerKeeper`; words in `hud_text.tres`, `beat_captura_us.tres`, `eusebio_talk.tres`.
- Sent: the peers robbed, with the word that the smugglers left. The run's state keeps one more flag, `captura_por_separado`. Nothing else is new on the wire.
- No price, loss or chance changes. A player alone hears about water before food when thirst is what kills their companion, Eusebio's new greeting, the whole answer of whoever is won over by a meal or a favour, and that the guard is back at sea when a sweep leaves at once; the rest reads as before.
