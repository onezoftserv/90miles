# Spec Delta

## ADDED Requirements

### Requirement: Sealed bundle
A player SHALL be able to tie up to 4 whole inventory stacks into one inventory slot, a sealed bundle (`jaba_amarrada`), with no workbench. The open bundle (`jaba_abierta.tres`) is a ground recipe: 1 cloth and 1 rope, 3 s, offered while the cloth is in the player's hand. A press on it with a stack in hand puts that whole stack on it; a keepsake, a secret item and a bundle never go on it. With nothing in hand that can go on it, or once it holds 4, holding interact 2 s ties it and the bundle goes to that player's inventory as one slot (refused, changing nothing, with no free slot or past the weight limit). An empty open bundle is taken down for its cloth and rope. The bundle weighs its own weight plus what it holds. While it is sealed nothing counts, takes or uses what is inside: it is not food to a gull, a raid crab or a night thief, recipes and item uses do not see it, and it changes hands whole; only a capture's confiscation reaches inside. Opening it is the bundle's use (1.5 s on the use button): each stack that fits comes out as it went in (count, uses left, freshness) and what does not fit stays tied; when the last one is out the bundle is gone and 1 cloth is left. A use that would bring nothing out is refused with its own line. The host owns the contents and sends them with the inventory to the player who carries it. One offline player makes, fills, ties and opens a bundle alone.

#### Scenario: Solo ties a bundle on a reef
- **GIVEN** one offline player on a generated reef with no workbench, carrying 1 cloth, 1 rope, 2 raw fish and 1 coconut
- **WHEN** they hold interact 3 s with the cloth in hand, press with the fish in hand, press with the coconut in hand, and hold interact 2 s with nothing in hand
- **THEN** nothing is tied at 1.7 s of the last hold; at 2 s they carry one bundle holding the 2 fish and the coconut, the cloth and rope are gone, and the open bundle has left the ground

#### Scenario: Nothing robs it
- **GIVEN** a player whose only food is 2 raw fish tied in a bundle
- **WHEN** a gull looks for food in their hand, or a thief takes up to 5 food
- **THEN** neither finds any, and the fish are still in the bundle

#### Scenario: Opening with no room
- **GIVEN** a player with a bundle of 2 stacks and every other slot full of things that do not stack with them
- **WHEN** they hold the use button on the bundle
- **THEN** the use is refused and the bundle is still sealed; after one slot is freed, one stack comes out and the other stays tied

#### Scenario: A capture searches the bundle
- **GIVEN** a captured player with a lighter and a fish tied in a bundle
- **WHEN** the capture takes the fire sources
- **THEN** the lighter is gone and the fish is still in the bundle

### Requirement: Freshness inside a bundle
Food tied up in a sealed bundle SHALL keep spoiling per stack on the host's clock at `JabaTuning.spoil_factor` times the pace of food carried loose. The shipped factor is 1: a bundle keeps thieves out, not time.

#### Scenario: Fish rots in the bundle
- **GIVEN** a solo player with 1 fresh raw fish tied in a bundle
- **WHEN** 100 s pass
- **THEN** the fish has 100 s less freshness; after its whole `spoil_s` more it comes out podrío

### Requirement: Bundles on the wire
In the inventory the host sends (one entry per slot, `[id, count, uses]`, with a fourth number for a stack that spoils), a slot that holds a sealed bundle SHALL carry instead a fourth element that is the list of the stacks inside it in that same form. A reader takes at most 8 stacks of a bundle, leaves out a malformed one, and never reads a bundle inside a bundle; a malformed slot stays empty.

#### Scenario: A forged bundle
- **WHEN** a client reads a slot whose list holds a string, a short array and 40 valid stacks
- **THEN** the junk is left out and at most 8 stacks are kept
