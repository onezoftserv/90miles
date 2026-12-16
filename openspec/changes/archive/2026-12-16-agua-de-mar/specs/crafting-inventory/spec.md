# Spec Delta

## ADDED Requirements

### Requirement: Seawater in a cup
While a container that scoops (the plastic jug) is the item in a player's hand and they stand in shallows or on a reef flat, interact SHALL offer to fill a cup of seawater: a 2 s hold after which the host adds one seawater cup to that player's bag. The container stays in hand and is not used up. It is offered only to that player, only while they can act, and only when nothing else is in reach; letting go early does nothing. A cup that does not fit is lost. Solo: one offline player fills a cup alone.

#### Scenario: Solo fills a cup of seawater
- **GIVEN** one offline player standing in the shallows with a plastic jug in hand
- **WHEN** they hold interact 2 s
- **THEN** they carry one seawater cup and still hold the jug

#### Scenario: Nothing on dry sand or with an empty hand
- **GIVEN** one offline player on dry sand with a plastic jug in hand, or in the shallows with nothing in hand
- **WHEN** they press interact
- **THEN** no cup of seawater is offered
