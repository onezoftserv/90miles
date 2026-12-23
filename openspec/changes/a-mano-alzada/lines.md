# A mano alzada: every line

Spanish first; the English keeps the joke, not the words. El amarillo says these over his head, by the HUD's call windows (`CoopSession.show_call`), so everybody on the island reads them wherever they are: at most 80 characters with the longest number in them. Chatting he is one more neighbor; with the minutes in his hand he is an official: whole words, and usted. The card's rows take 47 characters in large letters, two rows a heading. The libreta takes 125.

## 1. The assembly

| When | Español | English |
| --- | --- | --- |
| A vote opens | ¡Asamblea! A mano alzada, y quien no la alce que no se queje. | Assembly! Show of hands, and whoever keeps theirs down can't complain. |
| A hold at the post by whoever has called theirs on this island, to that player | Su moción ya consta en acta. Que la presente otra persona. | Your motion is already in the minutes. Let somebody else make one. |
| Somebody leaves the island before it closes | Se fueron en plena votación. Eso también se cuenta como voto. | They left in the middle of the vote. That counts as a vote too. |

The post's prompt where a hold calls one, with the heading now after it as always:

| Español | English |
| --- | --- |
| Pedir votación | Call a vote |

## 2. The minutes

One of these when a vote closes, the first that is true:

| When | Español | English |
| --- | --- | --- |
| a tie, and the arrow decides it | Empate. Manda la flecha, que no se cansa. Se aprueba por unanimidad. | A tie. The arrow decides: its arm never gets tired. Approved unanimously. |
| a tie, and it goes to who lost before | Empate. Gana quien perdió la otra vez. Se aprueba por unanimidad. | A tie. Whoever lost last time wins. Approved unanimously. |
| hands on both sides 1 | A favor, %s. En contra, %s. Se aprueba por unanimidad. | In favor, %s. Against, %s. Approved unanimously. |
| hands on both sides 2 | A favor, %s. En contra, %s, pero con cariño. Unanimidad. | In favor, %s. Against, %s, but with affection. Unanimous. |
| everybody's hand for the same | Todas las manos a favor. Sospechoso, pero se aprueba. | Every hand in favor. Suspicious, but approved. |
| no hand against, and somebody never raised one | A favor, %s. El resto, de acuerdo sin saberlo. Se aprueba. | In favor, %s. The rest agree and don't know it. Approved. |

The first of "both sides" is the first such vote of the run; after it, the two take turns. The numbers, for `%s`: uno, dos, tres / one, two, three.

To each player who lost, on their own notice row, after the minutes and the heading:

| When | Español | English |
| --- | --- | --- |
| the first time in the run | Perdió la votación. Se le autoriza a remar en desacuerdo. | You lost the vote. You are authorized to paddle under protest. |

In a run of one player, over the first turn beside him:

| Español | English |
| --- | --- |
| Un voto a favor. Uno en contra, de la misma persona, pero con disciplina. | One vote in favor. One against, from the same person. Order was maintained. |

Over the second, the tie that goes to who lost before.

## 3. The card

| What | Español | English |
| --- | --- | --- |
| Its title, with the seconds left | A mano alzada: %d s | Show of hands: %d s |
| The first row: its key, and the heading as the arrow says it | ↑ %s | ↑ %s |
| The second | ↓ %s | ↓ %s |

## 4. The libreta

| When | Español | English |
| --- | --- | --- |
| lost a vote, once a run | Votamos el rumbo a mano alzada. Perdí. Por lo menos me dieron permiso pa' no 'tar de acuerdo. | We voted on the heading by a show of hands. I lost. At least I got a permit to disagree. |
| won one with somebody against, once a run | Votamos el rumbo a mano alzada. Gané. Ahora tengo que poner cara de que sé pa' dónde vamos. | We voted on the heading by a show of hands. I won. Now I have to look like I know where we're going. |
