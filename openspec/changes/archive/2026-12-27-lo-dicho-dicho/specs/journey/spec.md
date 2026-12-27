## ADDED Requirements

### Requirement: Who is told that the heading is set
When the first of a party leaves an island with a fork ahead, or with the needle's two pieces, whoever is still ashore (or watches from there) SHALL read where they went and that the heading does not change any more, in words that speak of somebody else: "Ya hay quien salió pa'l cayo de la costa. El rumbo no se cambia." Who left SHALL read nothing of it. A lone player never does.

#### Scenario: One leaves, one stays
- **GIVEN** a host and a guest on an island with a fork ahead, its heading on the coast cay
- **WHEN** the host sets off without the guest
- **THEN** the guest reads "Ya hay quien salió pa'l cayo de la costa. El rumbo no se cambia." and the host does not

#### Scenario: Solo
- **GIVEN** exactly one offline player on an island with a fork ahead
- **WHEN** they set off
- **THEN** nothing is said of a heading that cannot change
