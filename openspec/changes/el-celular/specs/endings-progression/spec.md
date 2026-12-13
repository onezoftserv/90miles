# Spec Delta

## ADDED Requirements

### Requirement: Yunior's empty chair
When Yunior is lost in a run that ends in Los que llegamos, the ending picture SHALL set his empty chair with his cracked phone: dead when his charger errand was not done, lit beside its small solar panel when it was, the same as the line the scene reads. A chair role whose conditions do not hold against the run's flags SHALL leave nothing on the chair. Drawing only.

#### Scenario: Solo, landed with Papo, Yunior lost
- **GIVEN** one offline player who landed with Papo while Yunior died
- **WHEN** the ending is Los que llegamos and its picture is drawn
- **THEN** one empty chair is set, and it holds the charged phone if his charger errand was done, the dead phone otherwise, matching the scene's chair line

#### Scenario: A gated chair role
- **WHEN** a lost companion's only chair role names an icon and a flag the run did not set
- **THEN** its chair stands bare
