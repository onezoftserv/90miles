# Spec Delta

## ADDED Requirements

### Requirement: A companion who stayed
A companion whose fate is STAYED SHALL count as neither saved nor lost on the run summary, so it never rules out *Todos*, and SHALL fill no LOST role.

#### Scenario: He stayed, the rest arrived
- **GIVEN** a party of two that lands with Papo after leaving Tomás on the last island of his own will
- **WHEN** the ending is picked
- **THEN** it is *Todos*

### Requirement: El Viejo Tomás in the ending
Every ending scene SHALL hold a `wave` slot right after its title, which Tomás stayed SHALL fill with his wave from the last cay. Arrived, he SHALL fill *Todos*' `beach` and *Los que llegamos*' `pier`; died or left behind, *Los que llegamos*' `empty_chair` with his cap. With nobody filling it, a slot SHALL add no page.

#### Scenario: He waves in Solo
- **GIVEN** one offline player who lands after letting Tomás stay
- **WHEN** *Solo* plays
- **THEN** his wave is the page after the title
